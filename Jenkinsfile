pipeline {
    agent any

    triggers {
        pollSCM('H/2 * * * *')
    }

    environment {
        APP_NAME = 'shopcalc-146'
        APP_PORT = '8146'
        REG_NO   = 'sp23-bse-146'
    }

    stages {
        stage('Build') {
            steps {
                sh 'mvn -B compile'
            }
        }
        stage('Test') {
            steps {
                sh 'mvn -B test'
            }
            post {
                always {
                    junit 'target/surefire-reports/*.xml'
                }
            }
        }
        stage('Package') {
            steps {
                sh 'mvn -B package -DskipTests'
                archiveArtifacts artifacts: 'target/shopcalc.jar', fingerprint: true
            }
        }
        stage('Docker Build') {
            steps {
                sh "docker build -t ${APP_NAME}:${BUILD_NUMBER} ."
            }
        }
        stage('Approval') {
            steps {
                timeout(time: 5, unit: 'MINUTES') {
                    input message: "Deploy ${APP_NAME}:${BUILD_NUMBER} to port ${APP_PORT}?", ok: 'Deploy'
                }
            }
        }
        stage('Deploy') {
            steps {
                sh """
                    docker rm -f ${APP_NAME} || true
                    docker run -d --name ${APP_NAME} \
                      --restart unless-stopped \
                      -p ${APP_PORT}:8080 \
                      -e REG_NO=${REG_NO} \
                      ${APP_NAME}:${BUILD_NUMBER}
                """
            }
        }
        stage('Smoke Test') {
            steps {
                sh """
                    sleep 5
                    RES1=\$(curl -s http://localhost:${APP_PORT}/score?x=5 | tr -d '\\r\\n ')
                    RES2=\$(curl -s http://localhost:${APP_PORT}/score?x=10 | tr -d '\\r\\n ')
                    echo "score(5)=\$RES1 (expected 23), score(10)=\$RES2 (expected 43)"
                    test "\$RES1" = "23"
                    test "\$RES2" = "43"
                """
            }
        }
    }

    post {
        success {
            echo "SUCCESS: ${APP_NAME}:${BUILD_NUMBER} deployed and passed smoke tests on port ${APP_PORT}."
        }
        failure {
            echo "FAILURE: Pipeline ${BUILD_NUMBER} failed for ${APP_NAME}. Check stage logs."
        }
        always {
            sh 'docker image prune -f'
        }
    }
}
