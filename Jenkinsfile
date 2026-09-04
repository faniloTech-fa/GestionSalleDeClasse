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
                '''
            }
        }

        /*
         * ==========================================
         * 4. ARCHIVAGE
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

                        echo "======================================"
                        echo "DEPLOIEMENT PRE-PRODUCTION"
                        echo "======================================"
                        echo "Serveur : ${REMOTE}"
                        echo "WAR     : ${WAR}"
                        echo "Tomcat  : Tomcat 10.1"
                        echo "======================================"

                        /*
                         * --------------------------------------
                         * 1. TEST SSH
                         * --------------------------------------
                         */

                        echo "1. Test SSH vers VM2..."

                        ssh \
                            -o StrictHostKeyChecking=yes \
                            "$REMOTE" \
                            'hostname && systemctl is-active tomcat10'


                        /*
                         * --------------------------------------
                         * 2. COPIE DU WAR
                         * --------------------------------------
                         */

                        echo "2. Copie du WAR vers VM2..."

                        scp \
                            -o StrictHostKeyChecking=yes \
                            "$WAR" \
                            "$REMOTE:/tmp/GestionSalleDeClasse.war"


                        /*
                         * --------------------------------------
                         * 3. VERIFICATION DU WAR
                         * --------------------------------------
                         */

                        echo "3. Vérification du fichier sur VM2..."

                        ssh \
                            -o StrictHostKeyChecking=yes \
                            "$REMOTE" \
                            'ls -lh /tmp/GestionSalleDeClasse.war'


                        /*
                         * --------------------------------------
                         * 4. INSTALLATION DU WAR
                         * --------------------------------------
                         */

                        echo "4. Installation du WAR dans Tomcat 10.1..."

                        ssh \
                            -o StrictHostKeyChecking=yes \
                            "$REMOTE" \
                            'sudo install \
                                -o tomcat \
                                -g tomcat \
                                -m 0644 \
                                /tmp/GestionSalleDeClasse.war \
                                /opt/tomcat10.1/webapps/GestionSalleDeClasse.war'


                        /*
                         * --------------------------------------
                         * 5. REDÉMARRAGE TOMCAT
                         * --------------------------------------
                         */

                        echo "5. Redémarrage de Tomcat 10.1..."

                        ssh \
                            -o StrictHostKeyChecking=yes \
                            "$REMOTE" \
                            'sudo systemctl restart tomcat10'


                        /*
                         * --------------------------------------
                         * 6. VERIFICATION TOMCAT
                         * --------------------------------------
                         */

                        echo "6. Vérification de Tomcat 10.1..."

                        ssh \
                            -o StrictHostKeyChecking=yes \
                            "$REMOTE" \
                            'systemctl is-active --quiet tomcat10'


                        /*
                         * --------------------------------------
                         * 7. VERIFICATION DU WAR
                         * --------------------------------------
                         */

                        echo "7. Vérification du WAR..."

                        ssh \
                            -o StrictHostKeyChecking=yes \
                            "$REMOTE" \
                            'test -f /opt/tomcat10.1/webapps/GestionSalleDeClasse.war'


                        /*
                         * --------------------------------------
                         * 8. VERIFICATION DE L'APPLICATION
                         * --------------------------------------
                         */

                        echo "8. Vérification du déploiement de l'application..."

                        sleep 5

                        ssh \
                            -o StrictHostKeyChecking=yes \
                            "$REMOTE" \
                            'test -d /opt/tomcat10.1/webapps/GestionSalleDeClasse'


                        echo "======================================"
                        echo "DEPLOIEMENT VM2 TERMINE AVEC SUCCES"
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
            Application déployée sur VM2
            Tomcat : 10.1
            Java   : 21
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
