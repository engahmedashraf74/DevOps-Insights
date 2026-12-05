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

        stage('Login to Amazon ECR') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'aws-ecr-credentials',
                    usernameVariable: 'AWS_ACCESS_KEY_ID',
                    passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                )]) {
                    sh '''
                        set -eu
                        export AWS_DEFAULT_REGION="$AWS_REGION"
                        aws ecr get-login-password --region "$AWS_REGION" |
                          docker login --username AWS --password-stdin "$ECR_REGISTRY"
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
                    script {
                        def services = [
                            [name: 'adservice',             context: 'microservices/src/adservice'],
                            [name: 'cartservice',           context: 'microservices/src/cartservice/src'],
                            [name: 'checkoutservice',       context: 'microservices/src/checkoutservice'],
                            [name: 'currencyservice',       context: 'microservices/src/currencyservice'],
                            [name: 'emailservice',          context: 'microservices/src/emailservice'],
                            [name: 'frontend',              context: 'microservices/src/frontend'],
                            [name: 'paymentservice',        context: 'microservices/src/paymentservice'],
                            [name: 'productcatalogservice', context: 'microservices/src/productcatalogservice'],
                            [name: 'recommendationservice', context: 'microservices/src/recommendationservice'],
                            [name: 'shippingservice',       context: 'microservices/src/shippingservice']
                        ]

                        for (service in services) {
                            withEnv([
                                "SERVICE_NAME=${service.name}",
                                "SERVICE_CONTEXT=${service.context}"
                            ]) {
                                sh '''
                                    set -eu
                                    echo "Building $SERVICE_NAME..."
                                    docker build \
                                      -f "$SERVICE_CONTEXT/Dockerfile" \
                                      -t "$ECR_REGISTRY/$ECR_REPOSITORY/$SERVICE_NAME:$IMAGE_TAG" \
                                      -t "$ECR_REGISTRY/$ECR_REPOSITORY/$SERVICE_NAME:latest" \
                                      "$SERVICE_CONTEXT"

                                    docker push "$ECR_REGISTRY/$ECR_REPOSITORY/$SERVICE_NAME:$IMAGE_TAG"
                                    docker push "$ECR_REGISTRY/$ECR_REPOSITORY/$SERVICE_NAME:latest"
                                '''
                            }
                        }
                    }
                }
            }
        }
    }

    post {
        always {
            sh 'docker logout "$ECR_REGISTRY" || true'
        }
        success {
            echo "All 10 Online Boutique images were pushed to Amazon ECR."
            echo "Image tag: ${env.IMAGE_TAG}"
        }
        failure {
            echo 'CI pipeline failed. Check the stage logs above.'
        }
    }
}
