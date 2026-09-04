```groovy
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

        /*
         * ==========================================
         * 1. CHECKOUT
         * ==========================================
         */
        stage('Checkout') {

            steps {

                checkout scm
            }
        }


        /*
         * ==========================================
         * 2. BUILD + TEST
         * ==========================================
         */
        stage('Test and package') {

            steps {

                sh '''
                    set -eu

                    echo "======================================"
                    echo "JAVA"
                    echo "======================================"

                    java -version

                    echo ""
                    echo "======================================"
                    echo "MAVEN"
                    echo "======================================"

                    mvn -version

                    echo ""
                    echo "======================================"
                    echo "BUILD + TEST"
                    echo "======================================"

                    mvn -B clean test package
                '''
            }
        }


        /*
         * ==========================================
         * 3. VERIFICATION DU WAR
         * ==========================================
         */
        stage('Verify WAR') {

            steps {

                sh '''
                    set -eu

                    echo "======================================"
                    echo "VERIFICATION DU WAR"
                    echo "======================================"

                    ls -lh target/GestionSalleDeClasse.war

                    test -f target/GestionSalleDeClasse.war

                    echo "WAR valide."
                '''
            }
        }


        /*
         * ==========================================
         * 4. ARCHIVAGE DU WAR
         * ==========================================
         */
        stage('Archive artifact') {

            steps {

                archiveArtifacts(
                    artifacts: 'target/GestionSalleDeClasse.war',
                    fingerprint: true
                )
            }
        }


        /*
         * ==========================================
         * 5. DEPLOIEMENT VM2
         * ==========================================
         */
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

                        echo ""
                        echo "======================================"
                        echo "DEPLOIEMENT PRE-PRODUCTION"
                        echo "======================================"

                        echo "Serveur : ${REMOTE}"
                        echo "WAR     : ${WAR}"
                        echo "Tomcat  : Tomcat 10.1"
                        echo "Java    : 21"

                        echo ""
                        echo "======================================"
                        echo "1. TEST SSH"
                        echo "======================================"

                        ssh \
                            -o StrictHostKeyChecking=yes \
                            "${REMOTE}" \
                            "hostname"

                        echo ""
                        echo "Vérification de Tomcat..."

                        ssh \
                            -o StrictHostKeyChecking=yes \
                            "${REMOTE}" \
                            "systemctl is-active tomcat10"


                        echo ""
                        echo "======================================"
                        echo "2. COPIE DU WAR"
                        echo "======================================"

                        scp \
                            -o StrictHostKeyChecking=yes \
                            "${WAR}" \
                            "${REMOTE}:/tmp/GestionSalleDeClasse.war"


                        echo ""
                        echo "======================================"
                        echo "3. VERIFICATION DU WAR TEMPORAIRE"
                        echo "======================================"

                        ssh \
                            -o StrictHostKeyChecking=yes \
                            "${REMOTE}" \
                            "ls -lh /tmp/GestionSalleDeClasse.war"


                        echo ""
                        echo "======================================"
                        echo "4. INSTALLATION DU WAR"
                        echo "======================================"

                        ssh \
                            -o StrictHostKeyChecking=yes \
                            "${REMOTE}" \
                            "sudo -n /usr/bin/install \
                            -o tomcat \
                            -g tomcat \
                            -m 0644 \
                            /tmp/GestionSalleDeClasse.war \
                            /opt/tomcat10.1/webapps/GestionSalleDeClasse.war"


                        echo ""
                        echo "======================================"
                        echo "5. VERIFICATION DU WAR INSTALLE"
                        echo "======================================"

                        ssh \
                            -o StrictHostKeyChecking=yes \
                            "${REMOTE}" \
                            "sudo -n ls -lh /opt/tomcat10.1/webapps/GestionSalleDeClasse.war"


                        echo ""
                        echo "======================================"
                        echo "6. REDÉMARRAGE TOMCAT 10.1"
                        echo "======================================"

                        ssh \
                            -o StrictHostKeyChecking=yes \
                            "${REMOTE}" \
                            "sudo -n /usr/bin/systemctl restart tomcat10"


                        echo ""
                        echo "======================================"
                        echo "7. VERIFICATION TOMCAT"
                        echo "======================================"

                        sleep 3

                        ssh \
                            -o StrictHostKeyChecking=yes \
                            "${REMOTE}" \
                            "systemctl is-active tomcat10"


                        echo ""
                        echo "======================================"
                        echo "8. ATTENTE DU DEPLOIEMENT"
                        echo "======================================"

                        sleep 10


                        echo ""
                        echo "======================================"
                        echo "9. VERIFICATION APPLICATION"
                        echo "======================================"

                        ssh \
                            -o StrictHostKeyChecking=yes \
                            "${REMOTE}" \
                            "sudo -n ls -ld /opt/tomcat10.1/webapps/GestionSalleDeClasse"


                        echo ""
                        echo "======================================"
                        echo "DEPLOIEMENT VM2 REUSSI"
                        echo "======================================"
                    '''
                }
            }
        }
    }


    /*
     * ==========================================
     * POST BUILD
     * ==========================================
     */
    post {

        always {

            junit(
                allowEmptyResults: true,
                testResults: 'target/surefire-reports/*.xml'
            )

            cleanWs()
        }


        success {

            echo '''
            ======================================
            CI/CD TERMINE AVEC SUCCES
            ======================================

            Build       : SUCCESS
            WAR         : Généré
            VM2         : 192.168.56.13
            Tomcat      : 10.1
            Java        : 21
            Déploiement : SUCCESS

            ======================================
            '''
        }


        failure {

            echo '''
            ======================================
            ECHEC DU PIPELINE
            ======================================

            Vérifier les logs Jenkins.

            ======================================
            '''
        }
    }
}
```
