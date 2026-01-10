pipeline {
    agent any

    options {
        timestamps()
    }

    environment {
        REGISTRY = "ghcr.io"
        CREDS_ID = "ghcr"
        BRANCH = "${env.BRANCH_NAME ?: 'master'}"
        DOCKER_CLI = "docker"
    }

    stages {

        stage('Checkout') {
            steps {
                deleteDir()
                checkout scm
            }
        }

        stage('Debug workspace') {
            steps {
                sh 'ls -la'
            }
        }

        stage('Build image') {
            steps {
                sh '''
                  echo "Building Docker image..."
                  ${DOCKER_CLI} build -t ${IMAGE_NAME}:${BRANCH} .
                '''
            }
        }

        stage('Login to registry') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: CREDS_ID,
                        usernameVariable: 'REG_USER',
                        passwordVariable: 'REG_PASS'
                    )
                ]) {
                    sh '''
                      docker run --rm \
                        -v /var/run/docker.sock:/var/run/docker.sock \
                        ${DOCKER_CLI} \
                        sh -c "echo '$REG_PASS' | docker login ${REGISTRY} -u '$REG_USER' --password-stdin"
                    '''
                }
            }
        }

        stage('Push image') {
            steps {
                sh '''
                  docker run --rm \
                    -v /var/run/docker.sock:/var/run/docker.sock \
                    ${DOCKER_CLI} \
                    docker push ${IMAGE_NAME}:${BRANCH}
                '''
            }
        }
    }

    post {
        always {
            sh '''
              docker run --rm \
                -v /var/run/docker.sock:/var/run/docker.sock \
                ${DOCKER_CLI} \
                docker logout ghcr.io || true
            '''
        }
    }
}
