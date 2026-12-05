pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    triggers {
        pollSCM('H/5 * * * *')
    }

    environment {
        AWS_REGION     = 'eu-central-1'
        AWS_ACCOUNT_ID = '661609780585'
        ECR_REGISTRY   = '661609780585.dkr.ecr.eu-central-1.amazonaws.com'
        ECR_REPOSITORY = 'online-boutique'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                script {
                    env.LAST_COMMIT_MESSAGE = sh(
                        script: 'git log -1 --pretty=%s',
                        returnStdout: true
                    ).trim()

                    if (env.LAST_COMMIT_MESSAGE.startsWith('[skip ci]')) {
                        env.SKIP_CI = 'true'
                        echo 'GitOps-only commit detected. Skipping image build to prevent a CI loop.'
                    } else {
                        env.SKIP_CI = 'false'
                        env.IMAGE_TAG = sh(
                            script: 'git rev-parse --short=12 HEAD',
                            returnStdout: true
                        ).trim()
                        echo "Building images with tag: ${env.IMAGE_TAG}"
                    }
                }
            }
        }

        stage('Verify AWS Access') {
            when {
                expression { env.SKIP_CI != 'true' }
            }
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'aws-ecr-credentials',
                    usernameVariable: 'AWS_ACCESS_KEY_ID',
                    passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                )]) {
                    sh '''
                        set -eu
                        export AWS_DEFAULT_REGION="$AWS_REGION"
                        ACTUAL_ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
                        echo "Authenticated AWS account: $ACTUAL_ACCOUNT"
                        test "$ACTUAL_ACCOUNT" = "$AWS_ACCOUNT_ID"
                    '''
                }
            }
        }

        stage('Build and Push Microservices') {
            when {
                expression { env.SKIP_CI != 'true' }
            }
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'aws-ecr-credentials',
                    usernameVariable: 'AWS_ACCESS_KEY_ID',
                    passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                )]) {
                    sh '''
                        set -eu

                        export AWS_DEFAULT_REGION="$AWS_REGION"
                        export DOCKER_CONFIG="$WORKSPACE/.docker-ecr"
                        mkdir -p "$DOCKER_CONFIG"
                        trap 'docker logout "$ECR_REGISTRY" >/dev/null 2>&1 || true; rm -rf "$DOCKER_CONFIG"' EXIT

                        echo "Logging in to Amazon ECR..."
                        aws ecr get-login-password --region "$AWS_REGION" |
                          docker login --username AWS --password-stdin "$ECR_REGISTRY"

                        test -s "$DOCKER_CONFIG/config.json"

                        while IFS='|' read -r SERVICE_NAME SERVICE_CONTEXT; do
                            [ -n "$SERVICE_NAME" ] || continue
                            echo "Building $SERVICE_NAME..."
                            docker build \
                              -f "$SERVICE_CONTEXT/Dockerfile" \
                              -t "$ECR_REGISTRY/$ECR_REPOSITORY/$SERVICE_NAME:$IMAGE_TAG" \
                              -t "$ECR_REGISTRY/$ECR_REPOSITORY/$SERVICE_NAME:latest" \
                              "$SERVICE_CONTEXT"

                            echo "Pushing $SERVICE_NAME:$IMAGE_TAG..."
                            docker push "$ECR_REGISTRY/$ECR_REPOSITORY/$SERVICE_NAME:$IMAGE_TAG"

                            echo "Pushing $SERVICE_NAME:latest..."
                            docker push "$ECR_REGISTRY/$ECR_REPOSITORY/$SERVICE_NAME:latest"
                        done <<'SERVICES'
adservice|microservices/src/adservice
cartservice|microservices/src/cartservice/src
checkoutservice|microservices/src/checkoutservice
currencyservice|microservices/src/currencyservice
emailservice|microservices/src/emailservice
frontend|microservices/src/frontend
paymentservice|microservices/src/paymentservice
productcatalogservice|microservices/src/productcatalogservice
recommendationservice|microservices/src/recommendationservice
shippingservice|microservices/src/shippingservice
SERVICES
                    '''
                }
            }
        }

        stage('Update Kubernetes Manifests') {
            when {
                expression { env.SKIP_CI != 'true' }
            }
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'github-gitops-credentials',
                    usernameVariable: 'GIT_USERNAME',
                    passwordVariable: 'GIT_TOKEN'
                )]) {
                    sh '''
                        set -eu

                        MANIFEST_DIR="microservices/kubernetes-manifests"

                        for SERVICE_NAME in adservice cartservice checkoutservice currencyservice emailservice frontend paymentservice productcatalogservice recommendationservice shippingservice; do
                            MANIFEST="$MANIFEST_DIR/$SERVICE_NAME.yaml"
                            echo "Updating image tag in $MANIFEST"

                            sed -i -E "s|(^[[:space:]]*image:[[:space:]]*$ECR_REGISTRY/$ECR_REPOSITORY/$SERVICE_NAME:).*|\\1$IMAGE_TAG|" "$MANIFEST"

                            grep -q "$ECR_REGISTRY/$ECR_REPOSITORY/$SERVICE_NAME:$IMAGE_TAG" "$MANIFEST"
                        done

                        git config user.name "Jenkins CI"
                        git config user.email "jenkins-ci@users.noreply.github.com"
                        git add "$MANIFEST_DIR"/adservice.yaml \
                                "$MANIFEST_DIR"/cartservice.yaml \
                                "$MANIFEST_DIR"/checkoutservice.yaml \
                                "$MANIFEST_DIR"/currencyservice.yaml \
                                "$MANIFEST_DIR"/emailservice.yaml \
                                "$MANIFEST_DIR"/frontend.yaml \
                                "$MANIFEST_DIR"/paymentservice.yaml \
                                "$MANIFEST_DIR"/productcatalogservice.yaml \
                                "$MANIFEST_DIR"/recommendationservice.yaml \
                                "$MANIFEST_DIR"/shippingservice.yaml

                        if git diff --cached --quiet; then
                            echo "Kubernetes manifests already use image tag $IMAGE_TAG. Nothing to commit."
                            exit 0
                        fi

                        git commit -m "[skip ci] Update Kubernetes image tags to $IMAGE_TAG"

                        ASKPASS="$WORKSPACE/.git-askpass.sh"
                        cat > "$ASKPASS" <<'ASKPASS_SCRIPT'
#!/bin/sh
case "$1" in
    *Username*) printf '%s\\n' "$GIT_USERNAME" ;;
    *Password*) printf '%s\\n' "$GIT_TOKEN" ;;
    *) exit 1 ;;
esac
ASKPASS_SCRIPT
                        chmod 700 "$ASKPASS"
                        trap 'rm -f "$ASKPASS"' EXIT
                        export GIT_ASKPASS="$ASKPASS"
                        export GIT_TERMINAL_PROMPT=0

                        git push origin HEAD:main
                        echo "Updated Kubernetes manifests pushed to GitHub."
                    '''
                }
            }
        }
    }

    post {
        success {
            script {
                if (env.SKIP_CI == 'true') {
                    echo 'GitOps-only commit processed. No images rebuilt.'
                } else {
                    echo 'All 10 Online Boutique images were pushed to Amazon ECR.'
                    echo "Image tag: ${env.IMAGE_TAG}"
                    echo 'Kubernetes manifests were updated and pushed to GitHub.'
                }
            }
        }
        failure {
            echo 'CI/CD pipeline failed. Check the stage logs above.'
        }
    }
}
