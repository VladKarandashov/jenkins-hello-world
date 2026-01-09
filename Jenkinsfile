pipeline {
    agent any

    options {
        timestamps()
    }

    environment {
        REGISTRY = "ghcr.io"
        CREDS_ID = "ghcr"
    }

    stages {

        stage('Checkout') {
            steps {
                git branch: params.BRANCH,
                    url: params.REPO_URL
            }
        }

        stage('Build image') {
            steps {
                script {
                    sh """
                      docker build \
                        -t ${params.IMAGE_NAME}:${params.BRANCH} \
                        .
                    """
                }
            }
        }

        stage('Login to registry') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: env.CREDS_ID,
                        usernameVariable: 'REG_USER',
                        passwordVariable: 'REG_PASS'
                    )
                ]) {
                    sh '''
                      echo "$REG_PASS" | docker login $REGISTRY \
                        -u "$REG_USER" --password-stdin
                    '''
                }
            }
        }

        stage('Push image') {
            steps {
                sh """
                  docker push ${params.IMAGE_NAME}:${params.BRANCH}
                """
            }
        }
    }

    post {
        always {
            sh 'docker logout ghcr.io || true'
        }
    }
}
