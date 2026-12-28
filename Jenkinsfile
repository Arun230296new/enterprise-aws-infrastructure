
pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    parameters {
        choice(
            name: 'ACTION',
            choices: ['DESTROY'],
            description: 'Select DESTROY to remove 2027 Project AWS infrastructure'
        )

        string(
            name: 'STATE_BUCKET_NAME',
            defaultValue: 'enterprise-three-tier-tfstate-239568035114-ap-southeast-2',
            description: 'Existing Terraform state bucket'
        )
    }

    environment {
        AWS_DEFAULT_REGION = 'ap-southeast-2'
        EXPECTED_ACCOUNT_ID = '239568035114'
        TF_IN_AUTOMATION = 'true'
        SHARED_STATE_KEY = 'enterprise-aws-infrastructure/shared/terraform.tfstate'
        BOOTSTRAP_STATE_KEY = 'enterprise-aws-infrastructure/bootstrap/terraform.tfstate'
        GLOBAL_STATE_KEY = 'enterprise-aws-infrastructure/global/cloudfront-waf/terraform.tfstate'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Verify Destruction Request') {
            steps {
                script {
                    if (params.ACTION != 'DESTROY') {
                        error('Invalid action. Nothing will be deleted.')
                    }

                    if (!params.STATE_BUCKET_NAME?.trim()) {
                        error('Terraform state bucket name is required.')
                    }
                }

                sh '''
                    set -eu

                    ACCOUNT=$(aws sts get-caller-identity --query Account --output text)

                    echo "Connected AWS account: $ACCOUNT"
                    echo "Region: $AWS_DEFAULT_REGION"
                    echo "Action: $ACTION"

                    if [ "$ACCOUNT" != "$EXPECTED_ACCOUNT_ID" ]; then
                        echo "AWS ACCOUNT MISMATCH. STOPPING."
                        exit 1
                    fi

                    aws s3api head-bucket --bucket "$STATE_BUCKET_NAME"

                    TAG_PROJECT=$(aws s3api get-bucket-tagging \
                      --bucket "$STATE_BUCKET_NAME" \
                      --query "TagSet[?Key=='Project'].Value | [0]" \
                      --output text)

                    if [ "$TAG_PROJECT" != "enterprise-three-tier" ]; then
                        echo "State bucket project tag does not match."
                        echo "Expected enterprise-three-tier; found $TAG_PROJECT"
                        exit 1
                    fi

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

        stage('Approve Project Destruction') {
            steps {
                input(
                    message: 'WARNING: This pipeline will destroy the 2027 Project AWS infrastructure. Continue?',
                    ok: 'APPROVE DESTROY'
                )
            }
        }

        stage('Destroy Optional CloudFront and WAF') {
            steps {
                dir('terraform/global/cloudfront-waf') {
                    sh '''
                        set -eu

                        if aws s3api head-object \
                          --bucket "$STATE_BUCKET_NAME" \
                          --key "$GLOBAL_STATE_KEY" >/dev/null 2>&1; then

                            echo "Global Terraform state found."

                            terraform init -reconfigure -input=false \
                              -backend-config="bucket=${STATE_BUCKET_NAME}" \
                              -backend-config="key=${GLOBAL_STATE_KEY}" \
                              -backend-config="region=${AWS_DEFAULT_REGION}" \
                              -backend-config="encrypt=true" \
                              -backend-config="use_lockfile=true"

                            terraform state list

                            terraform plan \
                              -destroy \
                              -input=false \
                              -out=global-destroy.tfplan

                            terraform show global-destroy.tfplan
                        else
                            echo "No global CloudFront/WAF state found. Skipping."
                        fi
                    '''
                }
            }
        }

        stage('Approve Global Infrastructure Destruction') {
            steps {
                script {
                    def globalState = sh(
                        script: '''
                            aws s3api head-object \
                              --bucket "$STATE_BUCKET_NAME" \
                              --key "$GLOBAL_STATE_KEY" >/dev/null 2>&1
                        ''',
                        returnStatus: true
                    )

                    if (globalState == 0) {
                        input(
                            message: 'Approve destruction of optional CloudFront and WAF resources?',
                            ok: 'DESTROY GLOBAL RESOURCES'
                        )
                    }
                }
            }
        }

        stage('Apply Global Infrastructure Destruction') {
            steps {
                dir('terraform/global/cloudfront-waf') {
                    sh '''
                        set -eu

                        if aws s3api head-object \
                          --bucket "$STATE_BUCKET_NAME" \
                          --key "$GLOBAL_STATE_KEY" >/dev/null 2>&1; then

                            terraform apply -input=false global-destroy.tfplan
                        else
                            echo "No global resources to destroy."
                        fi
                    '''
                }
            }
        }

        stage('Remove Kubernetes Ingress Resources') {
            steps {
                sh '''
                    set -eu

                    if aws eks describe-cluster \
                      --name enterprise-three-tier-eks \
                      --region "$AWS_DEFAULT_REGION" >/dev/null 2>&1; then

                        aws eks update-kubeconfig \
                          --region "$AWS_DEFAULT_REGION" \
                          --name enterprise-three-tier-eks

                        echo "Removing Kubernetes ingress resources..."

                        kubectl delete ingress \
                          --all \
                          --all-namespaces \
                          --wait=true \
                          --timeout=10m || true

                        echo "Remaining ingress resources:"
                        kubectl get ingress --all-namespaces || true

                        echo "Waiting for load balancer cleanup..."
                        sleep 120

                    else
                        echo "EKS cluster is not available. Continuing."
                    fi
                '''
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

                        echo "Resources in shared state:"
                        terraform state list

                        terraform state pull > shared-state-backup.json
                        chmod 600 shared-state-backup.json
                    '''
                }
            }
        }

        stage('Disable RDS Deletion Protection') {
            steps {
                dir('terraform/platform/shared') {
                    sh '''
                        set -eu

                        sed -i \
                          's/deletion_protection[[:space:]]*=[[:space:]]*true/deletion_protection = false/' \
                          main.tf

                        grep -n deletion_protection main.tf

                        terraform plan \
                          -input=false \
                          -target=module.rds.aws_db_instance.main \
                          -out=rds-protection.tfplan
                    '''
                }
            }
        }

        stage('Approve RDS Protection Change') {
            steps {
                input(
                    message: 'Approve disabling RDS deletion protection?',
                    ok: 'APPROVE'
                )
            }
        }

        stage('Apply RDS Protection Change') {
            steps {
                dir('terraform/platform/shared') {
                    sh '''
                        set -eu
                        terraform apply -input=false rds-protection.tfplan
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

                        echo "Reviewing complete destroy plan..."
                        terraform show shared-destroy.tfplan
                    '''
                }
            }
        }

        stage('Approve Shared Infrastructure Destruction') {
            steps {
                input(
                    message: 'FINAL REVIEW: Approve deletion of EKS, RDS, VPC, NAT gateways, ECR, IAM and other shared Terraform resources? RDS final snapshot will be retained.',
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

        stage('Verify Shared Terraform State') {
            steps {
                dir('terraform/platform/shared') {
                    sh '''
                        set -eu

                        terraform state list > remaining-resources.txt

                        if [ -s remaining-resources.txt ]; then
                            echo "Resources remain in Terraform state:"
                            cat remaining-resources.txt
                            exit 1
                        fi

                        echo "Shared Terraform state is empty."
                    '''
                }
            }
        }

        stage('Backup and Migrate Bootstrap State Locally') {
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

                        echo "Backing up bootstrap Terraform state..."

                        terraform state pull > bootstrap-state-backup.json
                        chmod 600 bootstrap-state-backup.json

                        # Switch the bootstrap stack from S3 to local state.
                        sed -i '/backend "s3" {}/d' versions.tf

                        terraform init -migrate-state -force-copy -input=false

                        # This bucket is dedicated to the project.
                        # Remove all stored versions when destroying it.
                        sed -i \
                          's/force_destroy[[:space:]]*=[[:space:]]*false/force_destroy = true/' \
                          main.tf

                        echo "Bootstrap resources:"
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

        stage('Approve State Bucket Deletion') {
            steps {
                input(
                    message: 'FINAL WARNING: This deletes the dedicated Terraform state bucket and its stored state versions. Confirm that the local state backup exists.',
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

                        echo "Bootstrap stack destruction completed."
                    '''
                }
            }
        }

        stage('Final AWS Verification') {
            steps {
                sh '''
                    set -eu

                    echo "===== EKS ====="

                    if aws eks describe-cluster \
                      --name enterprise-three-tier-eks \
                      --region "$AWS_DEFAULT_REGION" >/dev/null 2>&1; then
                        echo "WARNING: EKS cluster still exists."
                    else
                        echo "EKS cluster not found."
                    fi

                    echo "===== RDS ====="

                    aws rds describe-db-instances \
                      --region "$AWS_DEFAULT_REGION" \
                      --query "DBInstances[?DBInstanceIdentifier=='enterprise-three-tier-mysql'].DBInstanceIdentifier" \
                      --output text

                    echo "===== VPC ====="

                    aws ec2 describe-vpcs \
                      --region "$AWS_DEFAULT_REGION" \
                      --filters "Name=tag:Project,Values=enterprise-three-tier" \
                      --query "Vpcs[].VpcId" \
                      --output text

                    echo "===== NAT GATEWAYS ====="

                    aws ec2 describe-nat-gateways \
                      --region "$AWS_DEFAULT_REGION" \
                      --filter "Name=tag:Project,Values=enterprise-three-tier" \
                      --query "NatGateways[?State!='deleted'].NatGatewayId" \
                      --output text

                    echo "===== LOAD BALANCERS ====="

                    aws elbv2 describe-load-balancers \
                      --region "$AWS_DEFAULT_REGION" \
                      --query "LoadBalancers[].LoadBalancerName" \
                      --output text

                    echo "===== STATE BUCKET ====="

                    if aws s3api head-bucket \
                      --bucket "$STATE_BUCKET_NAME" 2>/dev/null; then
                        echo "WARNING: State bucket still exists."
                    else
                        echo "State bucket not found."
                    fi

                    echo "===== VERIFICATION FINISHED ====="
                    echo "Review all output and any remaining AWS resources."
                '''
            }
        }
    }

    post {
        success {
            echo 'Cleanup pipeline completed. Review final verification and retained RDS snapshots.'
        }

        failure {
            echo 'Cleanup failed or stopped. Preserve Terraform state backups and inspect the failed stage before retrying.'
        }

        aborted {
            echo 'Cleanup aborted. AWS resources may be partially destroyed. Preserve Terraform state.'
        }
    }
}
