pipeline {

    agent any

    environment {
        VM2 = '192.168.56.13'
        VM3 = '192.168.56.14'

        APP_NAME = 'GestionSalleDeClasse'
        WAR_NAME = 'GestionSalleDeClasse.war'

        TOMCAT_HOME = '/opt/tomcat10.1'
        DEPLOY_USER = 'deploy'
    }

    stages {

        stage('Checkout') {
            steps {
                echo '=== CHECKOUT GITHUB ==='
                checkout scm
            }
        }

        stage('Build Maven') {
            steps {
                echo '=== BUILD MAVEN ==='

                sh '''
                    java -version
                    mvn -version

                    mvn -B clean test package
                '''
            }
        }

        stage('Archive WAR') {
            steps {
                echo '=== ARCHIVE WAR ==='

                archiveArtifacts artifacts: 'target/GestionSalleDeClasse.war',
                                 fingerprint: true
            }
        }

        stage('Deploy PRE-PROD VM2') {
            steps {

                echo '=== DEPLOY PRE-PROD VM2 ==='

                sshagent(credentials: ['tomcat-deploy-key']) {

                    sh '''
                        set -e

                        echo "Arrêt Tomcat VM2..."
                        ssh -o StrictHostKeyChecking=no ${DEPLOY_USER}@${VM2} \
                            "sudo systemctl stop tomcat10"

                        echo "Suppression ancienne application..."
                        ssh -o StrictHostKeyChecking=no ${DEPLOY_USER}@${VM2} \
                            "sudo rm -rf ${TOMCAT_HOME}/webapps/${APP_NAME}"

                        ssh -o StrictHostKeyChecking=no ${DEPLOY_USER}@${VM2} \
                            "sudo rm -f ${TOMCAT_HOME}/webapps/${WAR_NAME}"

                        echo "Envoi du WAR..."
                        scp -o StrictHostKeyChecking=no \
                            target/${WAR_NAME} \
                            ${DEPLOY_USER}@${VM2}:/tmp/${WAR_NAME}

                        echo "Installation du WAR..."
                        ssh -o StrictHostKeyChecking=no ${DEPLOY_USER}@${VM2} \
                            "sudo cp /tmp/${WAR_NAME} ${TOMCAT_HOME}/webapps/${WAR_NAME}"

                        ssh -o StrictHostKeyChecking=no ${DEPLOY_USER}@${VM2} \
                            "sudo chown tomcat:tomcat ${TOMCAT_HOME}/webapps/${WAR_NAME}"

                        ssh -o StrictHostKeyChecking=no ${DEPLOY_USER}@${VM2} \
                            "sudo chmod 644 ${TOMCAT_HOME}/webapps/${WAR_NAME}"

                        echo "Démarrage Tomcat VM2..."
                        ssh -o StrictHostKeyChecking=no ${DEPLOY_USER}@${VM2} \
                            "sudo systemctl start tomcat10"

                        sleep 10

                        echo "Vérification Tomcat VM2..."
                        ssh -o StrictHostKeyChecking=no ${DEPLOY_USER}@${VM2} \
                            "systemctl is-active --quiet tomcat10"

                        echo "PRE-PROD VM2 déployée."
                    '''
                }
            }
        }

        stage('Test PRE-PROD VM2') {
            steps {

                echo '=== TEST PRE-PROD VM2 ==='

                sh '''
                    set -e

                    echo "Test HTTP de l'application..."

                    HTTP_CODE=$(curl -s -o /dev/null \
                        -w "%{http_code}" \
                        --max-time 15 \
                        http://${VM2}:8080/${APP_NAME}/)

                    echo "HTTP VM2 = ${HTTP_CODE}"

                    if [ "$HTTP_CODE" != "200" ]; then
                        echo "ERREUR : PRE-PROD VM2 KO"
                        exit 1
                    fi

                    echo "PRE-PROD VM2 OK"
                '''
            }
        }

        stage('Deploy PRODUCTION VM3') {
            steps {

                echo '=== DEPLOY PRODUCTION VM3 ==='

                sshagent(credentials: ['tomcat-deploy-key']) {

                    sh '''
                        set -e

                        echo "PRE-PROD OK."
                        echo "Déploiement vers PRODUCTION VM3..."

                        echo "Arrêt Tomcat VM3..."
                        ssh -o StrictHostKeyChecking=no ${DEPLOY_USER}@${VM3} \
                            "sudo systemctl stop tomcat10"

                        echo "Suppression ancienne application..."
                        ssh -o StrictHostKeyChecking=no ${DEPLOY_USER}@${VM3} \
                            "sudo rm -rf ${TOMCAT_HOME}/webapps/${APP_NAME}"

                        ssh -o StrictHostKeyChecking=no ${DEPLOY_USER}@${VM3} \
                            "sudo rm -f ${TOMCAT_HOME}/webapps/${WAR_NAME}"

                        echo "Envoi du WAR vers VM3..."
                        scp -o StrictHostKeyChecking=no \
                            target/${WAR_NAME} \
                            ${DEPLOY_USER}@${VM3}:/tmp/${WAR_NAME}

                        echo "Installation du WAR..."
                        ssh -o StrictHostKeyChecking=no ${DEPLOY_USER}@${VM3} \
                            "sudo cp /tmp/${WAR_NAME} ${TOMCAT_HOME}/webapps/${WAR_NAME}"

                        ssh -o StrictHostKeyChecking=no ${DEPLOY_USER}@${VM3} \
                            "sudo chown tomcat:tomcat ${TOMCAT_HOME}/webapps/${WAR_NAME}"

                        ssh -o StrictHostKeyChecking=no ${DEPLOY_USER}@${VM3} \
                            "sudo chmod 644 ${TOMCAT_HOME}/webapps/${WAR_NAME}"

                        echo "Démarrage Tomcat VM3..."
                        ssh -o StrictHostKeyChecking=no ${DEPLOY_USER}@${VM3} \
                            "sudo systemctl start tomcat10"

                        sleep 10

                        echo "Vérification Tomcat VM3..."
                        ssh -o StrictHostKeyChecking=no ${DEPLOY_USER}@${VM3} \
                            "systemctl is-active --quiet tomcat10"

                        echo "PRODUCTION VM3 déployée."
                    '''
                }
            }
        }

        stage('Test PRODUCTION VM3') {
            steps {

                echo '=== TEST PRODUCTION VM3 ==='

                sh '''
                    set -e

                    HTTP_CODE=$(curl -s -o /dev/null \
                        -w "%{http_code}" \
                        --max-time 15 \
                        http://${VM3}:8080/${APP_NAME}/)

                    echo "HTTP VM3 = ${HTTP_CODE}"

                    if [ "$HTTP_CODE" != "200" ]; then
                        echo "ERREUR : PRODUCTION VM3 KO"
                        exit 1
                    fi

                    echo "PRODUCTION VM3 OK"
                '''
            }
        }
    }

    post {

        success {
            echo '======================================'
            echo ' CI/CD TERMINE AVEC SUCCES'
            echo ' PRE-PROD VM2 : OK'
            echo ' PRODUCTION VM3 : OK'
            echo '======================================'
        }

        failure {
            echo '======================================'
            echo ' CI/CD ECHOUE'
            echo ' La production ne sera déployée que si'
            echo ' le test PRE-PROD est réussi.'
            echo '======================================'
        }
    }
}