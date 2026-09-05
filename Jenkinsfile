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

        // =========================================================
        // 1. CHECKOUT
        // =========================================================

        stage('Checkout') {
            steps {
                echo '=== CHECKOUT GITHUB ==='

                checkout scm
            }
        }


        // =========================================================
        // 2. BUILD MAVEN
        // =========================================================

        stage('Build Maven') {
            steps {

                echo '=== BUILD MAVEN ==='

                sh '''
                    set -e

                    echo "======================================"
                    echo " VERSION JAVA"
                    echo "======================================"

                    java -version

                    echo "======================================"
                    echo " VERSION MAVEN"
                    echo "======================================"

                    mvn -version

                    echo "======================================"
                    echo " BUILD DU PROJET"
                    echo "======================================"

                    mvn -B clean test package

                    echo "======================================"
                    echo " VERIFICATION DU WAR"
                    echo "======================================"

                    if [ ! -f "target/${WAR_NAME}" ]; then
                        echo "ERREUR : WAR introuvable !"
                        exit 1
                    fi

                    ls -lh "target/${WAR_NAME}"

                    echo "BUILD MAVEN OK"
                '''
            }
        }


        // =========================================================
        // 3. ARCHIVE WAR
        // =========================================================

        stage('Archive WAR') {
            steps {

                echo '=== ARCHIVE WAR ==='

                archiveArtifacts artifacts: 'target/GestionSalleDeClasse.war',
                                 fingerprint: true
            }
        }


        // =========================================================
        // 4. DEPLOIEMENT VM2 PRE-PROD
        // =========================================================

        stage('Deploy PRE-PROD VM2') {

            steps {

                echo '=== DEPLOY PRE-PROD VM2 ==='

                sshagent(credentials: ['tomcat-deploy-key']) {

                    sh '''
                        set -e

                        echo "======================================"
                        echo " DEPLOIEMENT PRE-PROD VM2"
                        echo "======================================"

                        echo "1. Vérification connexion VM2..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM2} \
                            "hostname && whoami"


                        echo "2. Arrêt Tomcat VM2..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM2} \
                            "sudo -n systemctl stop tomcat10 || true"


                        echo "3. Attente arrêt complet de Tomcat VM2..."

                        TOMCAT_STOPPED=false

                        for i in $(seq 1 12); do

                            if ssh -o StrictHostKeyChecking=no \
                                ${DEPLOY_USER}@${VM2} \
                                "systemctl is-active --quiet tomcat10"; then

                                echo "Tomcat VM2 encore actif... tentative $i/12"

                                sleep 2

                            else

                                echo "Tomcat VM2 = ARRETE"

                                TOMCAT_STOPPED=true

                                break
                            fi

                        done


                        if [ "$TOMCAT_STOPPED" != "true" ]; then

                            echo "ERREUR : Tomcat VM2 ne s'est pas arrêté."

                            ssh -o StrictHostKeyChecking=no \
                                ${DEPLOY_USER}@${VM2} \
                                "sudo -n systemctl status tomcat10 --no-pager || true"

                            exit 1
                        fi


                        echo "4. Suppression ancienne application VM2..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM2} \
                            "sudo -n rm -rf ${TOMCAT_HOME}/webapps/${APP_NAME}"

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM2} \
                            "sudo -n rm -f ${TOMCAT_HOME}/webapps/${WAR_NAME}"


                        echo "5. Suppression ancien WAR temporaire VM2..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM2} \
                            "rm -f /tmp/${WAR_NAME}"


                        echo "6. Envoi du nouveau WAR vers VM2..."

                        scp -o StrictHostKeyChecking=no \
                            target/${WAR_NAME} \
                            ${DEPLOY_USER}@${VM2}:/tmp/${WAR_NAME}


                        echo "7. Vérification du WAR temporaire VM2..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM2} \
                            "ls -lh /tmp/${WAR_NAME}"


                        echo "8. Installation du WAR VM2..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM2} \
                            "sudo -n cp /tmp/${WAR_NAME} ${TOMCAT_HOME}/webapps/${WAR_NAME}"


                        echo "9. Configuration propriétaire VM2..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM2} \
                            "sudo -n chown tomcat:tomcat ${TOMCAT_HOME}/webapps/${WAR_NAME}"


                        echo "10. Configuration permissions VM2..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM2} \
                            "sudo -n chmod 644 ${TOMCAT_HOME}/webapps/${WAR_NAME}"


                        echo "11. Vérification installation WAR VM2..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM2} \
                            "sudo -n ls -lh ${TOMCAT_HOME}/webapps/${WAR_NAME}"


                        echo "12. Suppression WAR temporaire VM2..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM2} \
                            "rm -f /tmp/${WAR_NAME}"


                        echo "13. Démarrage Tomcat VM2..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM2} \
                            "sudo -n systemctl start tomcat10"


                        echo "14. Attente démarrage Tomcat VM2..."

                        TOMCAT_STARTED=false

                        for i in $(seq 1 24); do

                            if ssh -o StrictHostKeyChecking=no \
                                ${DEPLOY_USER}@${VM2} \
                                "systemctl is-active --quiet tomcat10"; then

                                echo "Tomcat VM2 = ACTIVE"

                                TOMCAT_STARTED=true

                                break

                            fi

                            echo "Tomcat VM2 pas encore actif... tentative $i/24"

                            sleep 5

                        done


                        if [ "$TOMCAT_STARTED" != "true" ]; then

                            echo "ERREUR : Tomcat VM2 ne démarre pas."

                            ssh -o StrictHostKeyChecking=no \
                                ${DEPLOY_USER}@${VM2} \
                                "sudo -n systemctl status tomcat10 --no-pager || true"

                            ssh -o StrictHostKeyChecking=no \
                                ${DEPLOY_USER}@${VM2} \
                                "sudo -n tail -n 100 ${TOMCAT_HOME}/logs/catalina.out || true"

                            exit 1
                        fi


                        echo "15. Attente du port 8080 VM2..."

                        PORT_READY=false

                        for i in $(seq 1 24); do

                            if ssh -o StrictHostKeyChecking=no \
                                ${DEPLOY_USER}@${VM2} \
                                "ss -lnt | grep -q ':8080 '"; then

                                echo "Port 8080 VM2 = OUVERT"

                                PORT_READY=true

                                break

                            fi

                            echo "Port 8080 VM2 pas encore disponible... tentative $i/24"

                            sleep 5

                        done


                        if [ "$PORT_READY" != "true" ]; then

                            echo "ERREUR : port 8080 VM2 indisponible."

                            ssh -o StrictHostKeyChecking=no \
                                ${DEPLOY_USER}@${VM2} \
                                "ss -lntp | grep 8080 || true"

                            ssh -o StrictHostKeyChecking=no \
                                ${DEPLOY_USER}@${VM2} \
                                "sudo -n systemctl status tomcat10 --no-pager || true"

                            ssh -o StrictHostKeyChecking=no \
                                ${DEPLOY_USER}@${VM2} \
                                "sudo -n tail -n 100 ${TOMCAT_HOME}/logs/catalina.out || true"

                            exit 1
                        fi


                        echo "======================================"
                        echo " VM2 PRE-PROD DEPLOYEE"
                        echo "======================================"
                    '''
                }
            }
        }


        // =========================================================
        // 5. TEST VM2
        // =========================================================

        stage('Test PRE-PROD VM2') {

            steps {

                echo '=== TEST PRE-PROD VM2 ==='

                sh '''
                    set -e

                    echo "======================================"
                    echo " TEST HTTP PRE-PROD VM2"
                    echo "======================================"

                    HTTP_OK=false

                    for i in $(seq 1 24); do

                        HTTP_CODE=$(curl -s \
                            -o /dev/null \
                            -w "%{http_code}" \
                            --connect-timeout 5 \
                            --max-time 10 \
                            http://${VM2}:8080/${APP_NAME}/ || true)


                        echo "Tentative HTTP VM2 $i/24 : HTTP = ${HTTP_CODE}"


                        if [ "$HTTP_CODE" = "200" ]; then

                            echo "======================================"
                            echo " PRE-PROD VM2 OK"
                            echo " HTTP = 200"
                            echo "======================================"

                            HTTP_OK=true

                            break
                        fi


                        sleep 5
                    done


                    if [ "$HTTP_OK" != "true" ]; then

                        echo "======================================"
                        echo " ERREUR : PRE-PROD VM2 KO"
                        echo " HTTP = ${HTTP_CODE}"
                        echo "======================================"


                        echo "Diagnostic VM2..."


                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM2} \
                            "sudo -n systemctl status tomcat10 --no-pager || true"


                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM2} \
                            "ss -lntp | grep 8080 || true"


                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM2} \
                            "sudo -n tail -n 100 ${TOMCAT_HOME}/logs/catalina.out || true"


                        exit 1
                    fi
                '''
            }
        }


        // =========================================================
        // 6. DEPLOIEMENT VM3 PRODUCTION
        // =========================================================

        stage('Deploy PRODUCTION VM3') {

            steps {

                echo '=== DEPLOY PRODUCTION VM3 ==='

                sshagent(credentials: ['tomcat-deploy-key']) {

                    sh '''
                        set -e

                        echo "======================================"
                        echo " DEPLOIEMENT PRODUCTION VM3"
                        echo "======================================"

                        echo "PRE-PROD VM2 validée avec HTTP 200."

                        echo "Déploiement autorisé vers VM3."


                        echo "1. Vérification connexion VM3..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM3} \
                            "hostname && whoami"


                        echo "2. Arrêt Tomcat VM3..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM3} \
                            "sudo -n systemctl stop tomcat10 || true"


                        echo "3. Attente arrêt complet de Tomcat VM3..."

                        TOMCAT_STOPPED=false

                        for i in $(seq 1 12); do

                            if ssh -o StrictHostKeyChecking=no \
                                ${DEPLOY_USER}@${VM3} \
                                "systemctl is-active --quiet tomcat10"; then

                                echo "Tomcat VM3 encore actif... tentative $i/12"

                                sleep 2

                            else

                                echo "Tomcat VM3 = ARRETE"

                                TOMCAT_STOPPED=true

                                break
                            fi

                        done


                        if [ "$TOMCAT_STOPPED" != "true" ]; then

                            echo "ERREUR : Tomcat VM3 ne s'est pas arrêté."

                            ssh -o StrictHostKeyChecking=no \
                                ${DEPLOY_USER}@${VM3} \
                                "sudo -n systemctl status tomcat10 --no-pager || true"

                            exit 1
                        fi


                        echo "4. Suppression ancienne application VM3..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM3} \
                            "sudo -n rm -rf ${TOMCAT_HOME}/webapps/${APP_NAME}"

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM3} \
                            "sudo -n rm -f ${TOMCAT_HOME}/webapps/${WAR_NAME}"


                        echo "5. Suppression ancien WAR temporaire VM3..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM3} \
                            "rm -f /tmp/${WAR_NAME}"


                        echo "6. Envoi du nouveau WAR vers VM3..."

                        scp -o StrictHostKeyChecking=no \
                            target/${WAR_NAME} \
                            ${DEPLOY_USER}@${VM3}:/tmp/${WAR_NAME}


                        echo "7. Vérification WAR temporaire VM3..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM3} \
                            "ls -lh /tmp/${WAR_NAME}"


                        echo "8. Installation WAR VM3..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM3} \
                            "sudo -n cp /tmp/${WAR_NAME} ${TOMCAT_HOME}/webapps/${WAR_NAME}"


                        echo "9. Configuration propriétaire VM3..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM3} \
                            "sudo -n chown tomcat:tomcat ${TOMCAT_HOME}/webapps/${WAR_NAME}"


                        echo "10. Configuration permissions VM3..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM3} \
                            "sudo -n chmod 644 ${TOMCAT_HOME}/webapps/${WAR_NAME}"


                        echo "11. Vérification installation WAR VM3..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM3} \
                            "sudo -n ls -lh ${TOMCAT_HOME}/webapps/${WAR_NAME}"


                        echo "12. Suppression WAR temporaire VM3..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM3} \
                            "rm -f /tmp/${WAR_NAME}"


                        echo "13. Démarrage Tomcat VM3..."

                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM3} \
                            "sudo -n systemctl start tomcat10"


                        echo "14. Attente démarrage Tomcat VM3..."

                        TOMCAT_STARTED=false

                        for i in $(seq 1 24); do

                            if ssh -o StrictHostKeyChecking=no \
                                ${DEPLOY_USER}@${VM3} \
                                "systemctl is-active --quiet tomcat10"; then

                                echo "Tomcat VM3 = ACTIVE"

                                TOMCAT_STARTED=true

                                break

                            fi

                            echo "Tomcat VM3 pas encore actif... tentative $i/24"

                            sleep 5

                        done


                        if [ "$TOMCAT_STARTED" != "true" ]; then

                            echo "ERREUR : Tomcat VM3 ne démarre pas."

                            ssh -o StrictHostKeyChecking=no \
                                ${DEPLOY_USER}@${VM3} \
                                "sudo -n systemctl status tomcat10 --no-pager || true"

                            ssh -o StrictHostKeyChecking=no \
                                ${DEPLOY_USER}@${VM3} \
                                "sudo -n tail -n 100 ${TOMCAT_HOME}/logs/catalina.out || true"

                            exit 1
                        fi


                        echo "15. Attente du port 8080 VM3..."

                        PORT_READY=false

                        for i in $(seq 1 24); do

                            if ssh -o StrictHostKeyChecking=no \
                                ${DEPLOY_USER}@${VM3} \
                                "ss -lnt | grep -q ':8080 '"; then

                                echo "Port 8080 VM3 = OUVERT"

                                PORT_READY=true

                                break

                            fi

                            echo "Port 8080 VM3 pas encore disponible... tentative $i/24"

                            sleep 5

                        done


                        if [ "$PORT_READY" != "true" ]; then

                            echo "ERREUR : port 8080 VM3 indisponible."


                            ssh -o StrictHostKeyChecking=no \
                                ${DEPLOY_USER}@${VM3} \
                                "ss -lntp | grep 8080 || true"


                            ssh -o StrictHostKeyChecking=no \
                                ${DEPLOY_USER}@${VM3} \
                                "sudo -n systemctl status tomcat10 --no-pager || true"


                            ssh -o StrictHostKeyChecking=no \
                                ${DEPLOY_USER}@${VM3} \
                                "sudo -n tail -n 100 ${TOMCAT_HOME}/logs/catalina.out || true"


                            exit 1
                        fi


                        echo "======================================"
                        echo " VM3 PRODUCTION DEPLOYEE"
                        echo "======================================"
                    '''
                }
            }
        }


        // =========================================================
        // 7. TEST PRODUCTION VM3
        // =========================================================

        stage('Test PRODUCTION VM3') {

            steps {

                echo '=== TEST PRODUCTION VM3 ==='

                sh '''
                    set -e

                    echo "======================================"
                    echo " TEST HTTP PRODUCTION VM3"
                    echo "======================================"

                    HTTP_OK=false


                    for i in $(seq 1 24); do

                        HTTP_CODE=$(curl -s \
                            -o /dev/null \
                            -w "%{http_code}" \
                            --connect-timeout 5 \
                            --max-time 10 \
                            http://${VM3}:8080/${APP_NAME}/ || true)


                        echo "Tentative HTTP VM3 $i/24 : HTTP = ${HTTP_CODE}"


                        if [ "$HTTP_CODE" = "200" ]; then

                            echo "======================================"
                            echo " PRODUCTION VM3 OK"
                            echo " HTTP = 200"
                            echo "======================================"

                            HTTP_OK=true

                            break
                        fi


                        sleep 5
                    done


                    if [ "$HTTP_OK" != "true" ]; then

                        echo "======================================"
                        echo " ERREUR : PRODUCTION VM3 KO"
                        echo " HTTP = ${HTTP_CODE}"
                        echo "======================================"


                        echo "Diagnostic VM3..."


                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM3} \
                            "sudo -n systemctl status tomcat10 --no-pager || true"


                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM3} \
                            "ss -lntp | grep 8080 || true"


                        ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM3} \
                            "sudo -n tail -n 100 ${TOMCAT_HOME}/logs/catalina.out || true"


                        exit 1
                    fi
                '''
            }
        }
    }


    // =============================================================
    // POST ACTIONS
    // =============================================================

    post {

        success {

            echo '======================================'
            echo '       CI/CD TERMINE AVEC SUCCES'
            echo '======================================'

            echo ' BUILD MAVEN        : OK'
            echo ' WAR                : OK'
            echo ' PRE-PROD VM2       : OK'
            echo ' TEST VM2           : HTTP 200'
            echo ' PRODUCTION VM3     : OK'
            echo ' TEST VM3           : HTTP 200'

            echo '======================================'
            echo ' APPLICATION DEPLOYEE'
            echo '======================================'
        }


        failure {

            echo '======================================'
            echo '           CI/CD ECHOUE'
            echo '======================================'

            echo ' Vérifiez le stage qui a échoué.'

            echo ' La production VM3 est déployée'
            echo ' uniquement si VM2 retourne HTTP 200.'

            echo '======================================'
        }
    }
}