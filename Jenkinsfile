
pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    parameters {
        string(
            name: 'STATE_BUCKET_NAME',
            defaultValue: 'enterprise-three-tier-tfstate-239568035114-ap-southeast-2',
            description: 'Existing Terraform state bucket'
        )

        string(
            name: 'CONFIRM_DESTROY',
            defaultValue: '',
            description: 'Type DESTROY-2027-PROJECT to enable cleanup'
        )

        booleanParam(
            name: 'DELETE_RDS_FINAL_SNAPSHOT',
            defaultValue: false,
            description: 'Delete database without retaining a final snapshot'
        )
    }

    environment {
        AWS_DEFAULT_REGION = 'ap-southeast-2'
        EXPECTED_ACCOUNT_ID = '239568035114'
        TF_IN_AUTOMATION = 'true'
        BOOTSTRAP_STATE_KEY = 'enterprise-aws-infrastructure/bootstrap/terraform.tfstate'
        SHARED_STATE_KEY = 'enterprise-aws-infrastructure/shared/terraform.tfstate'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Safety Verification') {
            steps {
                sh '''
                    set -eu

                    if [ "$CONFIRM_DESTROY" != "DESTROY-2027-PROJECT" ]; then
                        echo "Incorrect confirmation phrase. Nothing will be deleted."
                        exit 1
                    fi

                    ACTUAL_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)

                    echo "AWS account: $ACTUAL_ACCOUNT"
                    echo "AWS region: $AWS_DEFAULT_REGION"

                    if [ "$ACTUAL_ACCOUNT" != "$EXPECTED_ACCOUNT_ID" ]; then
                        echo "AWS ACCOUNT MISMATCH. STOPPING."
                        exit 1
                    fi

                    aws s3api head-bucket --bucket "$STATE_BUCKET_NAME"

                    aws s3api head-object \
                      --bucket "$STATE_BUCKET_NAME" \
                      --key "$SHARED_STATE_KEY"

                    aws s3api head-object \
                      --bucket "$STATE_BUCKET_NAME" \
                      --key "$BOOTSTRAP_STATE_KEY"

                    terraform version
                    aws --version
                '''
            }
        }

        stage('Approve Complete Project Destruction') {
            steps {
                input(
                    message: 'FINAL WARNING: Destroy the 2027 Project AWS infrastructure, including EKS, RDS, VPC, ECR, networking and supporting resources?',
                    ok: 'APPROVE DESTRUCTION'
                )
            }
        }

        stage('Remove Kubernetes Applications and Load Balancers') {
            steps {
                dir('terraform/platform/shared') {
                    sh '''
                        set -eu

                        if aws eks describe-cluster \
                          --name enterprise-three-tier-eks \
                          --region "$AWS_DEFAULT_REGION" >/dev/null 2>&1; then

                            aws eks update-kubeconfig \
                              --region "$AWS_DEFAULT_REGION" \
                              --name enterprise-three-tier-eks

                            echo "Removing Argo CD applications..."

                            kubectl delete applications.argoproj.io \
                              --all -n argocd \
                              --wait=false || true

                            echo "Removing Kubernetes ingress resources..."

                            kubectl delete ingress \
                              --all --all-namespaces \
                              --wait=true --timeout=180s || true

                            echo "Allowing AWS Load Balancer Controller to clean up AWS load balancers..."

                            sleep 120

                            kubectl get ingress -A || true
                        else
                            echo "EKS cluster is already absent. Continuing."
                        fi
                    '''
                }
            }
        }

        stage('Initialize Shared Terraform State') {
            steps {
                dir('terraform/platform/shared') {
                    sh '''
                        set -eu

                        terraform init -reconfigure -input=false \
                          -backend-config="bucket=${STATE_BUCKET_NAME}" \
                          -backend-config="key=${SHARED_STATE_KEY}" \
                          -backend-config="region=${AWS_DEFAULT_REGION}" \
                          -backend-config="encrypt=true" \
                          -backend-config="use_lockfile=true"

                        terraform state list
                    '''
                }
            }
        }

        stage('Disable RDS Deletion Protection') {
            steps {
                dir('terraform/platform/shared') {
                    sh '''
                        set -eu

                        # Change only the Jenkins workspace copy.
                        sed -i \
                          's/deletion_protection[[:space:]]*=[[:space:]]*true/deletion_protection = false/' \
                          main.tf

                        echo "RDS deletion protection configuration:"
                        grep -n deletion_protection main.tf

                        terraform plan \
                          -input=false \
                          -target=module.rds.aws_db_instance.main \
                          -out=rds-disable-protection.tfplan
                    '''
                }
            }
        }

        stage('Approve RDS Protection Change') {
            steps {
                input(
                    message: 'Approve disabling RDS deletion protection so Terraform can delete the database?',
                    ok: 'APPROVE'
                )
            }
        }

        stage('Apply RDS Protection Change') {
            steps {
                dir('terraform/platform/shared') {
                    sh '''
                        set -eu
                        terraform apply -input=false rds-disable-protection.tfplan
                    '''
                }
            }
        }

        stage('Prepare Database Deletion') {
            when {
                expression { params.DELETE_RDS_FINAL_SNAPSHOT }
            }
            steps {
                dir('terraform/platform/shared') {
                    sh '''
                        set -eu

                        # This option permanently removes the database without
                        # creating a final snapshot.
                        sed -i \
                          's/skip_final_snapshot[[:space:]]*=[[:space:]]*false/skip_final_snapshot = true/' \
                          ../../modules/rds/main.tf

                        sed -i \
                          '/final_snapshot_identifier[[:space:]]*=/d' \
                          ../../modules/rds/main.tf

                        echo "Database final snapshot disabled."
                    '''
                }
            }
        }

        stage('Create Shared Infrastructure Destroy Plan') {
            steps {
                dir('terraform/platform/shared') {
                    sh '''
                        set -eu

                        terraform plan \
                          -destroy \
                          -input=false \
                          -out=shared-destroy.tfplan

                        terraform show shared-destroy.tfplan
                    '''
                }
            }
        }

        stage('Approve Shared Infrastructure Destruction') {
            steps {
                input(
                    message: 'Review the Terraform destroy plan. Approve deletion of shared AWS infrastructure?',
                    ok: 'DESTROY SHARED INFRASTRUCTURE'
                )
            }
        }

        stage('Destroy Shared Infrastructure') {
            steps {
                dir('terraform/platform/shared') {
                    sh '''
                        set -eu
                        terraform apply -input=false shared-destroy.tfplan
                    '''
                }
            }
        }

        stage('Verify Shared Infrastructure State') {
            steps {
                dir('terraform/platform/shared') {
                    sh '''
                        set -eu

                        REMAINING=$(terraform state list)

                        if [ -n "$REMAINING" ]; then
                            echo "Terraform resources remain:"
                            echo "$REMAINING"
                            exit 1
                        fi

                        echo "Shared Terraform state is empty."
                    '''
                }
            }
        }

        stage('Prepare Bootstrap State Migration') {
            steps {
                dir('terraform/bootstrap') {
                    sh '''
                        set -eu

                        terraform init -reconfigure -input=false \
                          -backend-config="bucket=${STATE_BUCKET_NAME}" \
                          -backend-config="key=${BOOTSTRAP_STATE_KEY}" \
                          -backend-config="region=${AWS_DEFAULT_REGION}" \
                          -backend-config="encrypt=true" \
                          -backend-config="use_lockfile=true"

                        # Preserve the bootstrap state locally on the
                        # Jenkins agent before removing its S3 backend.
                        terraform state pull > bootstrap-state-backup.json
                        chmod 600 bootstrap-state-backup.json

                        # Switch from S3 backend to local Terraform state.
                        sed -i '/backend "s3" {}/d' versions.tf

                        terraform init -migrate-state -force-copy -input=false

                        # Let Terraform empty the versioned bucket during
                        # its final deletion.
                        sed -i \
                          's/force_destroy[[:space:]]*=[[:space:]]*false/force_destroy = true/' \
                          main.tf

                        terraform state list
                    '''
                }
            }
        }

        stage('Create Bootstrap Destroy Plan') {
            steps {
                dir('terraform/bootstrap') {
                    sh '''
                        set -eu

                        terraform plan \
                          -destroy \
                          -input=false \
                          -out=bootstrap-destroy.tfplan

                        terraform show bootstrap-destroy.tfplan
                    '''
                }
            }
        }

        stage('Approve Terraform State Bucket Deletion') {
            steps {
                input(
                    message: 'FINAL STEP: Approve deletion of the Terraform state bucket and its stored state versions?',
                    ok: 'DELETE STATE BUCKET'
                )
            }
        }

        stage('Destroy Bootstrap and State Bucket') {
            steps {
                dir('terraform/bootstrap') {
                    sh '''
                        set -eu

                        terraform apply -input=false bootstrap-destroy.tfplan

                        echo "Bootstrap resources destroyed."
                    '''
                }
            }
        }

        stage('Final AWS Verification') {
            steps {
                sh '''
                    set -eu

                    echo "Checking EKS..."

                    if aws eks describe-cluster \
                      --name enterprise-three-tier-eks \
                      --region "$AWS_DEFAULT_REGION" >/dev/null 2>&1; then
                        echo "WARNING: EKS cluster still exists."
                    else
                        echo "EKS cluster not found."
                    fi

                    echo "Checking RDS..."

                    aws rds describe-db-instances \
                      --region "$AWS_DEFAULT_REGION" \
                      --query "DBInstances[?DBInstanceIdentifier=='enterprise-three-tier-mysql'].DBInstanceIdentifier" \
                      --output text

                    echo "Checking VPC..."

                    aws ec2 describe-vpcs \
                      --region "$AWS_DEFAULT_REGION" \
                      --filters "Name=tag:Project,Values=enterprise-three-tier" \
                      --query "Vpcs[].VpcId" \
                      --output text

                    echo "Checking state bucket..."

                    if aws s3api head-bucket \
                      --bucket "$STATE_BUCKET_NAME" 2>/dev/null; then
                        echo "WARNING: State bucket still exists."
                    else
                        echo "Terraform state bucket not found."
                    fi

                    echo "Verification commands completed."
                    echo "Review warnings and AWS resource inventories."
                '''
            }
        }
    }

    post {
        success {
            echo 'Cleanup pipeline completed. Review final AWS verification and any retained database snapshots.'
        }

        failure {
            echo 'Cleanup stopped or failed. Do not delete remaining resources manually. Check the failed stage and preserve Terraform state for recovery.'
        }

        aborted {
            echo 'Cleanup was aborted. Resources may be partially deleted. Preserve Terraform state.'
        }
    }
}
