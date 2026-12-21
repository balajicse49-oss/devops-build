pipeline {
    agent any

    options {
        disableConcurrentBuilds()
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                sh 'git log -1 --oneline'
            }
        }

        stage('Build and Push Docker Image') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-creds',
                        usernameVariable: 'DOCKERHUB_USERNAME',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh 'chmod +x deploy.sh && ./deploy.sh dev'
                }
            }
        }

        stage('Deploy Application') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-creds',
                        usernameVariable: 'DOCKERHUB_USERNAME',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh 'chmod +x deploy.sh && ./deploy.sh dev'
                }
            }
        }

        stage('Health Check') {
            steps {
                sh 'curl --fail --silent --show-error http://127.0.0.1/health'
            }
        }
    }

    post {
        success {
            echo 'Development CI/CD pipeline completed successfully!'
        }
        failure {
            echo 'Pipeline failed. Check the stage logs.'
        }
    }
}

pipeline {
    agent any

    options {
        disableConcurrentBuilds()
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                sh 'git log -1 --oneline'
            }
        }

        stage('Build and Push Docker Image') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-creds',
                        usernameVariable: 'DOCKERHUB_USERNAME',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh 'chmod +x build.sh && BRANCH_OVERRIDE=dev ./build.sh'
                }
            }
        }

        stage('Deploy Application') {
            steps {
                sh 'chmod +x deploy.sh && ./deploy.sh dev'
            }
        }

        stage('Health Check') {
            steps {
                sh 'curl --fail --silent --show-error http://127.0.0.1/health'
            }
        }
    }

    post {
        success {
            echo 'Development CI/CD pipeline completed successfully!'
        }
        failure {
            echo 'Pipeline failed. Check the stage logs.'
        }
    }
}
