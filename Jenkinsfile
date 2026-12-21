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

        stage('Build and Push Production Image') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-creds',
                        usernameVariable: 'DOCKERHUB_USERNAME',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh 'chmod +x build.sh && BRANCH_OVERRIDE=master ./build.sh'
                }
            }
        }

        stage('Deploy Production Application') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-creds',
                        usernameVariable: 'DOCKERHUB_USERNAME',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh 'chmod +x deploy.sh && ./deploy.sh master'
                }
            }
        }

        stage('Production Health Check') {
            steps {
                sh 'curl --fail --silent --show-error http://127.0.0.1/health'
            }
        }
    }

    post {
        success {
            echo 'Production CI/CD pipeline completed successfully!'
        }
        failure {
            echo 'Production pipeline failed. Check the stage logs.'
        }
    }
}
