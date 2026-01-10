pipeline {
    agent any

    options {
        timestamps()
    }

    environment {
        DOCKER_CLI_IMAGE = "docker:28-cli"
        REGISTRY = "ghcr.io"
        CREDS_ID = "ghcr"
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
                  REAL_WORKSPACE=$(readlink -f "$WORKSPACE")
                  echo "Using workspace: $REAL_WORKSPACE"
                  ls -la "$REAL_WORKSPACE"

                  docker run --rm \
                    -e DOCKER_BUILDKIT=0 \
                    -v /var/run/docker.sock:/var/run/docker.sock \
                    -v "$REAL_WORKSPACE":"$REAL_WORKSPACE" \
                    -w "$REAL_WORKSPACE" \
                    ${DOCKER_CLI_IMAGE} \
                    docker build -t ${IMAGE_NAME}:${BRANCH} .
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
                        ${DOCKER_CLI_IMAGE} \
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
                    ${DOCKER_CLI_IMAGE} \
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
                ${DOCKER_CLI_IMAGE} \
                docker logout ghcr.io || true
            '''
        }
    }
}
