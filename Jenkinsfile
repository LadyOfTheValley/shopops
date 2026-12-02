
pipeline {
    agent any

    triggers {
        githubPush()
    }

    options {
        timestamps()
        skipDefaultCheckout()
    }

    environment {
        AWS_REGION     = 'us-east-1'
        AWS_ACCOUNT_ID = '767397890132'
        ECR_REGISTRY   = '767397890132.dkr.ecr.us-east-1.amazonaws.com'
        EKS_CLUSTER    = 'retail-store'
        IMAGE_TAG      = "${BUILD_NUMBER}"
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build Docker Images') {
            steps {
                script {
                    def services = [
                        'ui',
                        'catalog',
                        'cart',
                        'checkout',
                        'orders'
                    ]

                    for (service in services) {
                        sh """
                            docker build \
                                -t shopops-${service}:${IMAGE_TAG} \
                                src/${service}
                        """
                    }
                }
            }
        }

        stage('Trivy Security Scan') {
            steps {
                script {
                    def services = [
                        'ui',
                        'catalog',
                        'cart',
                        'checkout',
                        'orders'
                    ]

                    for (service in services) {
                        sh """
                            trivy image \
                                --exit-code 1 \
                                --severity HIGH,CRITICAL \
                                shopops-${service}:${IMAGE_TAG}
                        """
                    }
                }
            }
        }

        stage('Login to ECR') {
            steps {
                sh '''
                    aws ecr get-login-password \
                        --region $AWS_REGION |
                    docker login \
                        --username AWS \
                        --password-stdin $ECR_REGISTRY
                '''
            }
        }

        stage('Push Images to ECR') {
            steps {
                script {
                    def repositories = [
                        'ui': 'retail-ui',
                        'catalog': 'retail-catalog',
                        'cart': 'retail-cart',
                        'checkout': 'retail-checkout',
                        'orders': 'retail-orders'
                    ]

                    repositories.each { service, repository ->
                        sh """
                            docker tag \
                                shopops-${service}:${IMAGE_TAG} \
                                ${ECR_REGISTRY}/${repository}:${IMAGE_TAG}

                            docker push \
                                ${ECR_REGISTRY}/${repository}:${IMAGE_TAG}
                        """
                    }
                }
            }
        }

        stage('Configure EKS Access') {
            steps {
                sh '''
                    aws eks update-kubeconfig \
                        --region $AWS_REGION \
                        --name $EKS_CLUSTER

                    kubectl get nodes
                '''
            }
        }

        
        
        stage('Deploy to EKS') {
            steps {
                script {
                    def deployments = [
                        [namespace: 'ui',       deployment: 'ui',       container: 'ui',       repository: 'retail-ui'],
                        [namespace: 'catalog',  deployment: 'catalog',  container: 'catalog',  repository: 'retail-catalog'],
                        [namespace: 'carts',    deployment: 'carts',    container: 'carts',    repository: 'retail-cart'],
                        [namespace: 'checkout', deployment: 'checkout', container: 'checkout', repository: 'retail-checkout'],
                        [namespace: 'orders',   deployment: 'orders',   container: 'orders',   repository: 'retail-orders']
                    ]

                    deployments.each { service ->
                        sh """
                            kubectl set image \
                                deployment/${service.deployment} \
                                ${service.container}=${ECR_REGISTRY}/${service.repository}:${IMAGE_TAG} \
                                --namespace=${service.namespace}
                        """
                    }
                }
            }
        }

        stage('Verify Rollout') {
            steps {
                script {
                    def deployments = [
                        [namespace: 'ui', deployment: 'ui'],
                        [namespace: 'catalog', deployment: 'catalog'],
                        [namespace: 'carts', deployment: 'carts'],
                        [namespace: 'checkout', deployment: 'checkout'],
                        [namespace: 'orders', deployment: 'orders']
                    ]

                    deployments.each { service ->
                        sh """
                            kubectl rollout status \
                                deployment/${service.deployment} \
                                --namespace=${service.namespace} \
                                --timeout=300s
                        """
                    }
                }
            }
        }


        stage('Verify Rollout') {
            steps {
                script {
                    def deployments = [
                        [namespace: 'ui', deployment: 'ui'],
                        [namespace: 'catalog', deployment: 'catalog'],
                        [namespace: 'carts', deployment: 'carts'],
                        [namespace: 'checkout', deployment: 'checkout']
                    ]

                    deployments.each { service ->
                        sh """
                            kubectl rollout status \
                                deployment/${service.deployment} \
                                --namespace=${service.namespace} \
                                --timeout=300s
                        """
                    }
                }
            }
        }


        stage('Verify Rollout') {
            steps {
                echo 'Rollout verification commands will be added after confirming deployment details.'
            }
        }
    }

    post {
        success {
            echo 'ShopOps CI/CD pipeline completed successfully!'
        }

        failure {
            echo 'ShopOps CI/CD pipeline failed. Check the logs.'
        }
    }
}
