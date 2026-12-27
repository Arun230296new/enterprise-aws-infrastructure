pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    parameters {
        string(name: 'STATE_BUCKET_NAME', defaultValue: 'enterprise-three-tier-tfstate-239568035114-ap-southeast-2', description: 'Terraform state bucket')
        booleanParam(name: 'RUN_GLOBAL_CLOUDFRONT_WAF', defaultValue: false, description: 'Enable after ALB is available')
        string(name: 'ALB_ORIGIN_DOMAIN_NAME', defaultValue: '', description: 'ALB origin DNS name')
    }

    environment {
        AWS_DEFAULT_REGION = 'ap-southeast-2'
        EXPECTED_ACCOUNT_ID = '239568035114'
        TF_IN_AUTOMATION = 'true'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Verify AWS Account') {
            steps {
                sh '''
                    set -eu
                    ACTUAL_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
                    echo "Connected AWS account: $ACTUAL_ACCOUNT"
                    [ "$ACTUAL_ACCOUNT" = "$EXPECTED_ACCOUNT_ID" ] || exit 1
                '''
            }
        }

        stage('Bootstrap State Bucket - Plan') {
            steps {
                dir('terraform/bootstrap') {
                    sh '''
                        set -eu
                        terraform init -input=false
                        terraform fmt -check -recursive
                        terraform validate
                        terraform plan -input=false \
                          -var="state_bucket_name=${STATE_BUCKET_NAME}" \
                          -out=bootstrap.tfplan
                    '''
                }
            }
        }

        stage('Approve State Bucket') {
            steps {
                input message: 'Review and approve creation of the Terraform state bucket?', ok: 'Approve'
            }
        }

        stage('Bootstrap State Bucket - Apply') {
            steps {
                dir('terraform/bootstrap') {
                    sh 'terraform apply -input=false bootstrap.tfplan'
                }
            }
        }

        stage('Shared Infrastructure - Plan') {
            steps {
                dir('terraform/platform/shared') {
                    sh '''
                        set -eu
                        terraform init -reconfigure -input=false \
                          -backend-config="bucket=${STATE_BUCKET_NAME}" \
                          -backend-config="key=enterprise-aws-infrastructure/shared/terraform.tfstate" \
                          -backend-config="region=${AWS_DEFAULT_REGION}" \
                          -backend-config="encrypt=true" \
                          -backend-config="use_lockfile=true"
                        terraform fmt -check -recursive
                        terraform validate
                        terraform plan -input=false -out=shared.tfplan
                    '''
                }
            }
        }

        stage('Approve Shared Infrastructure') {
            steps {
                input message: 'Review and approve VPC, EKS, ECR, RDS and supporting infrastructure?', ok: 'Approve'
            }
        }

        stage('Shared Infrastructure - Apply') {
            steps {
                dir('terraform/platform/shared') {
                    sh 'terraform apply -input=false shared.tfplan'
                }
            }
        }

        stage('CloudFront WAF - Plan') {
            when {
                expression { params.RUN_GLOBAL_CLOUDFRONT_WAF }
            }
            steps {
                script {
                    if (!params.ALB_ORIGIN_DOMAIN_NAME?.trim()) {
                        error('ALB_ORIGIN_DOMAIN_NAME is required.')
                    }
                }
                dir('terraform/global/cloudfront-waf') {
                    sh '''
                        set -eu
                        terraform init -reconfigure -input=false \
                          -backend-config="bucket=${STATE_BUCKET_NAME}" \
                          -backend-config="key=enterprise-aws-infrastructure/global/cloudfront-waf/terraform.tfstate" \
                          -backend-config="region=${AWS_DEFAULT_REGION}" \
                          -backend-config="encrypt=true" \
                          -backend-config="use_lockfile=true"
                        terraform fmt -check -recursive
                        terraform validate
                        terraform plan -input=false \
                          -var="alb_origin_domain_name=${ALB_ORIGIN_DOMAIN_NAME}" \
                          -out=global.tfplan
                    '''
                }
            }
        }

        stage('Approve CloudFront WAF') {
            when {
                expression { params.RUN_GLOBAL_CLOUDFRONT_WAF }
            }
            steps {
                input message: 'Review and approve CloudFront and WAF deployment?', ok: 'Approve'
            }
        }

        stage('CloudFront WAF - Apply') {
            when {
                expression { params.RUN_GLOBAL_CLOUDFRONT_WAF }
            }
            steps {
                dir('terraform/global/cloudfront-waf') {
                    sh 'terraform apply -input=false global.tfplan'
                }
            }
        }
    }

    post {
        success {
            echo 'Infrastructure pipeline completed.'
        }
        failure {
            echo 'Infrastructure pipeline failed. Review console output.'
        }
    }
}
