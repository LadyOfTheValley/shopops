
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
                        'ui', 'catalog', 'cart', 'checkout', 'orders'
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

        stage('Trivy Security Scan fixed') {
            steps {
                script {
                    def services = [
                        'ui', 'catalog', 'cart', 'checkout', 'orders'
                    ]

                    sh """
                        export TMPDIR=/var/tmp
                        mkdir -p /var/lib/jenkins/.cache/trivy
                    """

		for (service in services) {
            def ignoreFileArg = ''
            if (service == 'cart') {
                ignoreFileArg = '--ignorefile .trivyignore-cart'
            } else if (service == 'orders') {
                ignoreFileArg = '--ignorefile .trivyignore-orders'
            }
    		sh """
        		export TMPDIR=/var/tmp

        		trivy image \
            		--cache-dir /var/lib/jenkins/.cache/trivy \
            		--exit-code 1 \
            		--severity HIGH,CRITICAL \
            		${ignoreFileArg} \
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
                withCredentials([
                    string(credentialsId: 'aws-access-key-id', variable: 'AWS_ACCESS_KEY_ID'),
                    string(credentialsId: 'aws-secret-access-key', variable: 'AWS_SECRET_ACCESS_KEY'),
                    string(credentialsId: 'aws-session-token', variable: 'AWS_SESSION_TOKEN')
                ]) {
                    sh '''
                        aws sts get-caller-identity

                        aws eks update-kubeconfig \
                            --region $AWS_REGION \
                            --name $EKS_CLUSTER

                        kubectl get nodes
                    '''
                }
            }
        }

        stage('Deploy to EKS') {
            steps {
                withCredentials([
                    string(credentialsId: 'aws-access-key-id', variable: 'AWS_ACCESS_KEY_ID'),
                    string(credentialsId: 'aws-secret-access-key', variable: 'AWS_SECRET_ACCESS_KEY'),
                    string(credentialsId: 'aws-session-token', variable: 'AWS_SESSION_TOKEN')
                ]) {
                    script {
                        def deployments = [
                            [deployment: 'ui',       container: 'ui',       repository: 'retail-ui'],
                            [deployment: 'catalog',  container: 'catalog',  repository: 'retail-catalog'],
                            [deployment: 'carts',    container: 'carts',    repository: 'retail-cart'],
                            [deployment: 'checkout', container: 'checkout', repository: 'retail-checkout'],
                            [deployment: 'orders',   container: 'orders',   repository: 'retail-orders']
                        ]

                        deployments.each { service ->
                            sh """
                                kubectl set image \
                                    deployment/${service.deployment} \
                                    ${service.container}=${ECR_REGISTRY}/${service.repository}:${IMAGE_TAG} \
                                    --namespace=retail
                            """
                        }
                    }
                }
            }
        }

        stage('Verify Rollout') {
            steps {
                withCredentials([
                    string(credentialsId: 'aws-access-key-id', variable: 'AWS_ACCESS_KEY_ID'),
                    string(credentialsId: 'aws-secret-access-key', variable: 'AWS_SECRET_ACCESS_KEY'),
                    string(credentialsId: 'aws-session-token', variable: 'AWS_SESSION_TOKEN')
                ]) {
                    script {
                        def deployments = [
                            'ui', 'catalog', 'carts', 'checkout', 'orders'
                        ]

                        deployments.each { deployment ->
                            sh """
                                kubectl rollout status \
                                    deployment/${deployment} \
                                    --namespace=retail \
                                    --timeout=300s
                            """
                        }
                    }
                }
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
