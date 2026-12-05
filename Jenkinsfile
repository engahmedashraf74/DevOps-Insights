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
                    env.IMAGE_TAG = sh(
                        script: 'git rev-parse --short=12 HEAD',
                        returnStdout: true
                    ).trim()
                    echo "Building images with tag: ${env.IMAGE_TAG}"
                }
            }
        }

        stage('Verify AWS Access') {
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
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'aws-ecr-credentials',
                    usernameVariable: 'AWS_ACCESS_KEY_ID',
                    passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                )]) {
                    sh '''
                        set -eu

                        # Keep Docker login and all pushes on the same temporary Docker config.
                        export AWS_DEFAULT_REGION="$AWS_REGION"
                        export DOCKER_CONFIG="$WORKSPACE/.docker-ecr"
                        mkdir -p "$DOCKER_CONFIG"
                        trap 'docker logout "$ECR_REGISTRY" >/dev/null 2>&1 || true; rm -rf "$DOCKER_CONFIG"' EXIT

                        echo "Logging in to Amazon ECR..."
                        aws ecr get-login-password --region "$AWS_REGION" |
                          docker login --username AWS --password-stdin "$ECR_REGISTRY"

                        echo "Verifying Docker authentication..."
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
    }

    post {
        success {
            echo "All 10 Online Boutique images were pushed to Amazon ECR."
            echo "Image tag: ${env.IMAGE_TAG}"
        }
        failure {
            echo 'CI pipeline failed. Check the stage logs above.'
        }
    }
}
