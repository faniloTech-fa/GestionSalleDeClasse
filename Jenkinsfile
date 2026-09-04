pipeline {
    agent any

    tools {
        jdk 'JDK-21'
        maven 'Maven-3.6.3'
    }

    options {
        skipDefaultCheckout(true)
        timestamps()
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '20'))
    }

    parameters {
        booleanParam(
            name: 'DEPLOY',
            defaultValue: true,
            description: 'Déployer automatiquement vers la VM de pré-production'
        )

        string(
            name: 'DEPLOY_HOST',
            defaultValue: '192.168.56.13',
            description: 'Adresse IP de la VM de pré-production'
        )

        string(
            name: 'DEPLOY_USER',
            defaultValue: 'deploy',
            description: 'Utilisateur SSH de déploiement'
        )
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Test and package') {
            steps {
                sh '''
                    set -eu

                    echo "======================================"
                    echo "JAVA"
                    echo "======================================"
                    java -version

                    echo "======================================"
                    echo "MAVEN"
                    echo "======================================"
                    mvn -version

                    echo "======================================"
                    echo "BUILD + TEST"
                    echo "======================================"

                    mvn -B clean test package
                '''
            }
        }

        stage('Verify WAR') {
            steps {
                sh '''
                    set -eu

                    echo "======================================"
                    echo "VERIFICATION DU WAR"
                    echo "======================================"

                    ls -lh target/GestionSalleDeClasse.war

                    test -f target/GestionSalleDeClasse.war
                '''
            }
        }

        stage('Archive artifact') {
            steps {
                archiveArtifacts(
                    artifacts: 'target/GestionSalleDeClasse.war',
                    fingerprint: true
                )
            }
        }

        stage('Deploy to VM2') {
            when {
                expression {
                    params.DEPLOY
                }
            }

            steps {
                sshagent(credentials: ['tomcat-deploy-key']) {

                    sh '''
                        set -eu

                        WAR="target/GestionSalleDeClasse.war"
                        REMOTE="${DEPLOY_USER}@${DEPLOY_HOST}"

                        echo "======================================"
                        echo "DEPLOIEMENT PRE-PRODUCTION"
                        echo "======================================"
                        echo "Serveur : ${REMOTE}"
                        echo "WAR     : ${WAR}"
                        echo "======================================"

                        echo "1. Copie du WAR vers VM2..."

                        scp \
                            -o IdentitiesOnly=yes \
                            -o StrictHostKeyChecking=yes \
                            "$WAR" \
                            "$REMOTE:/tmp/GestionSalleDeClasse.war"

                        echo "2. Installation du WAR dans Tomcat..."

                        ssh \
                            -o IdentitiesOnly=yes \
                            -o StrictHostKeyChecking=yes \
                            "$REMOTE" \
                            'sudo install \
                                -o tomcat \
                                -g tomcat \
                                -m 0644 \
                                /tmp/GestionSalleDeClasse.war \
                                /var/lib/tomcat9/webapps/GestionSalleDeClasse.war'

                        echo "3. Redémarrage de Tomcat..."

                        ssh \
                            -o IdentitiesOnly=yes \
                            -o StrictHostKeyChecking=yes \
                            "$REMOTE" \
                            'sudo systemctl restart tomcat9'

                        echo "4. Vérification de Tomcat..."

                        ssh \
                            -o IdentitiesOnly=yes \
                            -o StrictHostKeyChecking=yes \
                            "$REMOTE" \
                            'systemctl is-active --quiet tomcat9'

                        echo "5. Vérification du WAR..."

                        ssh \
                            -o IdentitiesOnly=yes \
                            -o StrictHostKeyChecking=yes \
                            "$REMOTE" \
                            'test -f /var/lib/tomcat9/webapps/GestionSalleDeClasse.war'

                        echo "======================================"
                        echo "DEPLOIEMENT TERMINE"
                        echo "======================================"
                    '''
                }
            }
        }
    }

    post {

        always {
            junit(
                allowEmptyResults: true,
                testResults: 'target/surefire-reports/*.xml'
            )

            cleanWs()
        }

        success {
            echo 'CI/CD réussi : application déployée sur VM2.'
        }

        failure {
            echo 'Le pipeline a échoué.'
        }
    }
}