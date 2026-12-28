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
        BOOTSTRAP_STATE_KEY = 'enterprise-aws-infrastructure/bootstrap/terraform.tfstate'
        STATE_BUCKET_NAME = "${params.STATE_BUCKET_NAME}"
        ALB_ORIGIN_DOMAIN_NAME = "${params.ALB_ORIGIN_DOMAIN_NAME}"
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
                    [ "$ACTUAL_ACCOUNT" = "$EXPECTED_ACCOUNT_ID" ] || {
                        echo "AWS account mismatch. Stopping."
                        exit 1
                    }
                '''
            }
        }

        stage('Bootstrap State Bucket - Plan') {
            steps {
                dir('terraform/bootstrap') {
                    sh '''
                        set -eu

                        if aws s3api head-object \
                          --bucket "$STATE_BUCKET_NAME" \
                          --key "$BOOTSTRAP_STATE_KEY" >/dev/null 2>&1; then

                            echo "Existing remote bootstrap state found."
                            terraform init -reconfigure -input=false \
                              -backend-config="bucket=${STATE_BUCKET_NAME}" \
                              -backend-config="key=${BOOTSTRAP_STATE_KEY}" \
                              -backend-config="region=${AWS_DEFAULT_REGION}" \
                              -backend-config="encrypt=true" \
                              -backend-config="use_lockfile=true"

                        elif aws s3api head-bucket \
                          --bucket "$STATE_BUCKET_NAME" 2>/dev/null; then

                            echo "Existing state bucket found. Recovering Terraform state."

                            terraform init -migrate-state -force-copy -input=false \
                              -backend-config="bucket=${STATE_BUCKET_NAME}" \
                              -backend-config="key=${BOOTSTRAP_STATE_KEY}" \
                              -backend-config="region=${AWS_DEFAULT_REGION}" \
                              -backend-config="encrypt=true" \
                              -backend-config="use_lockfile=true"

                            echo "Existing local bootstrap state migrated to S3."

                        else
                            echo "First bootstrap run. Preparing temporary local state."
                            cp versions.tf versions.tf.s3
                            sed -i '/backend "s3" {}/d' versions.tf
                            terraform init -backend=false -input=false
                        fi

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

        stage('Bootstrap State Bucket - Apply and Migrate State') {
            steps {
                dir('terraform/bootstrap') {
                    sh '''
                        set -eu

                        terraform apply -input=false bootstrap.tfplan

                        if [ -f versions.tf.s3 ]; then
                            mv versions.tf.s3 versions.tf

                            terraform init -migrate-state -force-copy -input=false \
                              -backend-config="bucket=${STATE_BUCKET_NAME}" \
                              -backend-config="key=${BOOTSTRAP_STATE_KEY}" \
                              -backend-config="region=${AWS_DEFAULT_REGION}" \
                              -backend-config="encrypt=true" \
                              -backend-config="use_lockfile=true"

                            echo "Bootstrap state successfully migrated to S3."
                        fi
                    '''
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
                        JENKINS_PUBLIC_IP=$(curl -4fsS https://checkip.amazonaws.com | tr -d '[:space:]')

echo "Jenkins public IP: ${JENKINS_PUBLIC_IP}"

case "$JENKINS_PUBLIC_IP" in
    *.*.*.*) ;;
    *)
        echo "Unable to detect Jenkins public IPv4 address."
        exit 1
        ;;
esac

# Generate a valid Terraform JSON variable file.
printf '{"cluster_public_access_cidrs":["%s/32"]}\n' \
  "$JENKINS_PUBLIC_IP" > jenkins.auto.tfvars.json

echo "Generated Terraform variable file:"
cat jenkins.auto.tfvars.json

terraform plan -input=false \
  -var-file=jenkins.auto.tfvars.json \
  -out=shared.tfplan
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

        stage('Kubernetes Platform Bootstrap') {
            steps {
                dir('terraform/platform/shared') {
                    sh '''
                        set -eu

                        for required_file in \
                          platform/storage/gp3-storageclass.yaml \
                          platform/argocd/projects/enterprise-platform.yaml \
                          platform/argocd/applicationsets/enterprise-environments.yaml \
                          platform/helm/argocd/values.yaml \
                          platform/helm/argo-rollouts/values.yaml \
                          platform/helm/external-secrets/values.yaml \
                          platform/helm/external-secrets/cluster-secret-store.yaml \
                          platform/ingress/aws-load-balancer-controller/values.yaml \
                          platform/logging/namespace.yaml \
                          platform/logging/fluent-bit/values.yaml \
                          platform/monitoring/namespace.yaml \
                          platform/monitoring/prometheus/values.yaml \
                          platform/observability/opentelemetry/namespace.yaml \
                          platform/observability/opentelemetry/values.yaml; do
                            test -f "$WORKSPACE/$required_file" || {
                                echo "Required platform file missing: $required_file"
                                exit 1
                            }
                        done

                        echo "Installing Helm if required..."
                        mkdir -p "$WORKSPACE/bin"
                        if ! command -v helm >/dev/null 2>&1; then
                            HELM_VERSION="v3.17.3"
                            curl -fsSL "https://get.helm.sh/helm-${HELM_VERSION}-linux-amd64.tar.gz" -o "$WORKSPACE/helm.tgz"
                            tar -xzf "$WORKSPACE/helm.tgz" -C "$WORKSPACE"
                            install "$WORKSPACE/linux-amd64/helm" "$WORKSPACE/bin/helm"
                            rm -rf "$WORKSPACE/linux-amd64" "$WORKSPACE/helm.tgz"
                        fi
                        export PATH="$WORKSPACE/bin:/snap/bin:$PATH"

                        aws eks update-kubeconfig \
                          --region "$AWS_DEFAULT_REGION" \
                          --name enterprise-three-tier-eks

                        echo "Waiting for six EKS workers to become Ready..."

                        READY_COUNT=0

                        for attempt in $(seq 1 60); do

                          READY_COUNT=$(kubectl get nodes --no-headers 2>/dev/null | awk '$2 ~ /^Ready/ {count++} END {print count+0}')

                          echo "Ready workers: $READY_COUNT / 6"

                          if [ "$READY_COUNT" -ge 6 ]; then

                            break

                          fi

                          sleep 30

                        done

                        if [ "$READY_COUNT" -lt 6 ]; then

                          echo "Six Ready workers were not available."

                          kubectl get nodes -o wide

                          exit 1

                        fi

                        kubectl get nodes -o wide
                        VPC_ID=$(terraform output -raw vpc_id)
                        ESO_ROLE=$(terraform output -raw external_secrets_role_arn)
                        ALB_ROLE=$(terraform output -raw load_balancer_controller_role_arn)
                        FLUENT_ROLE=$(terraform output -raw fluent_bit_role_arn)

                        helm repo add argo https://argoproj.github.io/argo-helm
                        helm repo add external-secrets https://charts.external-secrets.io
                        helm repo add eks https://aws.github.io/eks-charts
                        helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
                        helm repo add open-telemetry https://open-telemetry.github.io/opentelemetry-helm-charts
                        helm repo update

                        # Persistent storage
                        kubectl apply -f "$WORKSPACE/platform/storage/gp3-storageclass.yaml"

                        # Argo CD

                        # Remove the previous stuck Redis initialization Job before retrying.
                        kubectl delete job argocd-redis-secret-init --namespace argocd --ignore-not-found=true

                        helm upgrade --install argocd argo/argo-cd \
                          --namespace argocd --create-namespace \
                          --values "$WORKSPACE/platform/helm/argocd/values.yaml" \
                          --wait --timeout 5m

                        kubectl apply -f "$WORKSPACE/platform/argocd/projects/enterprise-platform.yaml"

                        # Argo Rollouts
                        helm upgrade --install argo-rollouts argo/argo-rollouts \
                          --namespace argo-rollouts --create-namespace \
                          --values "$WORKSPACE/platform/helm/argo-rollouts/values.yaml" \
                          --wait --timeout 10m

                        # External Secrets Operator and AWS IRSA
                        sed "s|REPLACE_WITH_EXTERNAL_SECRETS_ROLE_ARN|$ESO_ROLE|g" \
                          "$WORKSPACE/platform/helm/external-secrets/values.yaml" \
                          > "$WORKSPACE/external-secrets-values.yaml"

                        helm upgrade --install external-secrets external-secrets/external-secrets \
                          --namespace external-secrets --create-namespace \
                          --values "$WORKSPACE/external-secrets-values.yaml" \
                          --wait --timeout 10m

                        kubectl apply -f "$WORKSPACE/platform/helm/external-secrets/cluster-secret-store.yaml"

                        # AWS Load Balancer Controller and AWS IRSA
                        sed -e "s|REPLACE_WITH_TERRAFORM_VPC_ID|$VPC_ID|g" \
                            -e "s|REPLACE_WITH_LOAD_BALANCER_CONTROLLER_ROLE_ARN|$ALB_ROLE|g" \
                          "$WORKSPACE/platform/ingress/aws-load-balancer-controller/values.yaml" \
                          > "$WORKSPACE/alb-controller-values.yaml"

                        helm upgrade --install aws-load-balancer-controller eks/aws-load-balancer-controller \
                          --namespace kube-system \
                          --set clusterName=enterprise-three-tier-eks \
                          --values "$WORKSPACE/alb-controller-values.yaml" \
                          --wait --timeout 10m

                        # Fluent Bit and CloudWatch logging
                        kubectl apply -f "$WORKSPACE/platform/logging/namespace.yaml"
                        sed "s|REPLACE_WITH_FLUENT_BIT_IRSA_ROLE_ARN|$FLUENT_ROLE|g" \
                          "$WORKSPACE/platform/logging/fluent-bit/values.yaml" \
                          > "$WORKSPACE/fluent-bit-values.yaml"

                        helm template fluent-bit eks/aws-for-fluent-bit --version 0.2.0 --namespace logging --values "$WORKSPACE/fluent-bit-values.yaml" >/dev/null
                        helm upgrade --install fluent-bit eks/aws-for-fluent-bit --version 0.2.0 \
                          --namespace logging \
                          --values "$WORKSPACE/fluent-bit-values.yaml" \
                          --wait --timeout 10m

                        # Grafana admin credential: persist securely in SSM.
                        kubectl apply -f "$WORKSPACE/platform/monitoring/namespace.yaml"
                        GRAFANA_PARAM="/enterprise-three-tier/grafana/admin-password"
                        if aws ssm get-parameter --name "$GRAFANA_PARAM" --with-decryption >/dev/null 2>&1; then
                            GRAFANA_PASSWORD=$(aws ssm get-parameter --name "$GRAFANA_PARAM" --with-decryption --query Parameter.Value --output text)
                        else
                            GRAFANA_PASSWORD=$(openssl rand -hex 24)
                            aws ssm put-parameter --name "$GRAFANA_PARAM" --type SecureString --value "$GRAFANA_PASSWORD" --description "Enterprise Grafana admin password"
                        fi

                        kubectl create secret generic grafana-admin \
                          --namespace monitoring \
                          --from-literal=admin-user=admin \
                          --from-literal=admin-password="$GRAFANA_PASSWORD" \
                          --dry-run=client -o yaml | kubectl apply -f -

                        unset GRAFANA_PASSWORD

                        helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
                          --namespace monitoring \
                          --values "$WORKSPACE/platform/monitoring/prometheus/values.yaml" \
                          --wait --timeout 15m

                        # OpenTelemetry Collector
                        kubectl apply -f "$WORKSPACE/platform/observability/opentelemetry/namespace.yaml"
                        helm template opentelemetry-collector open-telemetry/opentelemetry-collector --version 0.114.0 --namespace observability --values "$WORKSPACE/platform/observability/opentelemetry/values.yaml" >/dev/null
                        helm upgrade --install opentelemetry-collector open-telemetry/opentelemetry-collector --version 0.114.0 \
                          --namespace observability \
                          --values "$WORKSPACE/platform/observability/opentelemetry/values.yaml" \
                          --wait --timeout 10m
                        # Bootstrap GitOps from its root Application.
                        curl -fsSL "https://raw.githubusercontent.com/Arun230296new/enterprise-kubernetes-gitops/main/bootstrap/root-application.yaml" -o "$WORKSPACE/root-application.yaml"
                        kubectl apply -f "$WORKSPACE/root-application.yaml"
                        echo "Platform bootstrap completed. Checking platform pods..."
                        kubectl get applications -n argocd
kubectl get pods -A -o wide
for NS in qa prod; do
  echo "===== $NS pod failures ====="
  kubectl get pods -n "$NS" --no-headers | while read POD READY STATUS REST; do
    case "$STATUS" in
      ImagePullBackOff|ErrImagePull|CrashLoopBackOff)
        kubectl describe pod "$POD" -n "$NS"
        kubectl logs "$POD" -n "$NS" --all-containers --tail=100 || true
        ;;
    esac
  done
  kubectl get events -n "$NS" --sort-by=.lastTimestamp | tail -40
done
kubectl get service backend-service -n prod
kubectl get endpoints backend-service -n prod
                    '''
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


