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

    /*
     * =========================================================
     * CHECKOUT
     * =========================================================
     */
    stage('Checkout') {
        steps {
            echo '=== CHECKOUT GITHUB ==='

            checkout scm
        }
    }


    /*
     * =========================================================
     * BUILD MAVEN
     * =========================================================
     */
    stage('Build Maven') {
        steps {
            echo '=== BUILD MAVEN ==='

            sh '''
                set -e

                echo "=== VERSION JAVA ==="
                java -version

                echo "=== VERSION MAVEN ==="
                mvn -version

                echo "=== BUILD DU PROJET ==="
                mvn -B clean test package

                echo "=== VERIFICATION DU WAR ==="

                if [ ! -f "target/${WAR_NAME}" ]; then
                    echo "ERREUR : WAR introuvable !"
                    exit 1
                fi

                ls -lh "target/${WAR_NAME}"

                echo "BUILD MAVEN OK"
            '''
        }
    }


    /*
     * =========================================================
     * ARCHIVE WAR
     * =========================================================
     */
    stage('Archive WAR') {
        steps {
            echo '=== ARCHIVE WAR ==='

            archiveArtifacts artifacts: 'target/GestionSalleDeClasse.war',
                             fingerprint: true
        }
    }


    /*
     * =========================================================
     * DEPLOY PRE-PROD VM2
     * =========================================================
     */
    stage('Deploy PRE-PROD VM2') {
        steps {

            echo '=== DEPLOY PRE-PROD VM2 ==='

            sshagent(credentials: ['tomcat-deploy-key']) {

                sh '''
                    set -e

                    echo "======================================"
                    echo " DEPLOIEMENT PRE-PROD VM2"
                    echo "======================================"

                    echo "1. Arrêt Tomcat VM2..."

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM2} \
                        "sudo systemctl stop tomcat10"

                    echo "2. Suppression ancienne application..."

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM2} \
                        "sudo rm -rf ${TOMCAT_HOME}/webapps/${APP_NAME}"

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM2} \
                        "sudo rm -f ${TOMCAT_HOME}/webapps/${WAR_NAME}"

                    echo "3. Suppression ancien WAR temporaire..."

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM2} \
                        "sudo rm -f /tmp/${WAR_NAME}"

                    echo "4. Envoi du nouveau WAR..."

                    scp -o StrictHostKeyChecking=no \
                        target/${WAR_NAME} \
                        ${DEPLOY_USER}@${VM2}:/tmp/${WAR_NAME}

                    echo "5. Vérification du WAR temporaire..."

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM2} \
                        "ls -lh /tmp/${WAR_NAME}"

                    echo "6. Installation du WAR..."

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM2} \
                        "sudo cp /tmp/${WAR_NAME} ${TOMCAT_HOME}/webapps/${WAR_NAME}"

                    echo "7. Configuration propriétaire..."

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM2} \
                        "sudo chown tomcat:tomcat ${TOMCAT_HOME}/webapps/${WAR_NAME}"

                    echo "8. Configuration permissions..."

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM2} \
                        "sudo chmod 644 ${TOMCAT_HOME}/webapps/${WAR_NAME}"

                    echo "9. Suppression WAR temporaire..."

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM2} \
                        "rm -f /tmp/${WAR_NAME}"

                    echo "10. Démarrage Tomcat VM2..."

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM2} \
                        "sudo systemctl start tomcat10"

                    echo "11. Attente du démarrage de Tomcat..."

                    for i in $(seq 1 12); do

                        if ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM2} \
                            "systemctl is-active --quiet tomcat10"; then

                            echo "Tomcat VM2 = ACTIVE"
                            break
                        fi

                        echo "Tomcat VM2 pas encore prêt... tentative $i/12"
                        sleep 5

                        if [ "$i" -eq 12 ]; then
                            echo "ERREUR : Tomcat VM2 ne démarre pas !"
                            exit 1
                        fi

                    done

                    echo "PRE-PROD VM2 déployée avec succès."
                '''
            }
        }
    }


    /*
     * =========================================================
     * TEST PRE-PROD VM2
     * =========================================================
     */
    stage('Test PRE-PROD VM2') {
        steps {

            echo '=== TEST PRE-PROD VM2 ==='

            sh '''
                set -e

                echo "Test HTTP de l'application VM2..."

                HTTP_CODE=$(curl -s -o /dev/null \
                    -w "%{http_code}" \
                    --max-time 15 \
                    http://${VM2}:8080/${APP_NAME}/)

                echo "HTTP VM2 = ${HTTP_CODE}"

                if [ "$HTTP_CODE" != "200" ]; then

                    echo "======================================"
                    echo " ERREUR : PRE-PROD VM2 KO"
                    echo " HTTP CODE = ${HTTP_CODE}"
                    echo "======================================"

                    exit 1
                fi

                echo "======================================"
                echo " PRE-PROD VM2 OK"
                echo " HTTP = 200"
                echo "======================================"
            '''
        }
    }


    /*
     * =========================================================
     * DEPLOY PRODUCTION VM3
     * =========================================================
     */
    stage('Deploy PRODUCTION VM3') {
        steps {

            echo '=== DEPLOY PRODUCTION VM3 ==='

            sshagent(credentials: ['tomcat-deploy-key']) {

                sh '''
                    set -e

                    echo "======================================"
                    echo " DEPLOIEMENT PRODUCTION VM3"
                    echo "======================================"

                    echo "PRE-PROD VM2 validée."
                    echo "Déploiement autorisé vers VM3."

                    echo "1. Arrêt Tomcat VM3..."

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM3} \
                        "sudo systemctl stop tomcat10"

                    echo "2. Suppression ancienne application..."

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM3} \
                        "sudo rm -rf ${TOMCAT_HOME}/webapps/${APP_NAME}"

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM3} \
                        "sudo rm -f ${TOMCAT_HOME}/webapps/${WAR_NAME}"

                    echo "3. Suppression ancien WAR temporaire..."

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM3} \
                        "sudo rm -f /tmp/${WAR_NAME}"

                    echo "4. Envoi du nouveau WAR vers VM3..."

                    scp -o StrictHostKeyChecking=no \
                        target/${WAR_NAME} \
                        ${DEPLOY_USER}@${VM3}:/tmp/${WAR_NAME}

                    echo "5. Vérification du WAR temporaire..."

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM3} \
                        "ls -lh /tmp/${WAR_NAME}"

                    echo "6. Installation du WAR..."

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM3} \
                        "sudo cp /tmp/${WAR_NAME} ${TOMCAT_HOME}/webapps/${WAR_NAME}"

                    echo "7. Configuration propriétaire..."

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM3} \
                        "sudo chown tomcat:tomcat ${TOMCAT_HOME}/webapps/${WAR_NAME}"

                    echo "8. Configuration permissions..."

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM3} \
                        "sudo chmod 644 ${TOMCAT_HOME}/webapps/${WAR_NAME}"

                    echo "9. Suppression WAR temporaire..."

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM3} \
                        "rm -f /tmp/${WAR_NAME}"

                    echo "10. Démarrage Tomcat VM3..."

                    ssh -o StrictHostKeyChecking=no \
                        ${DEPLOY_USER}@${VM3} \
                        "sudo systemctl start tomcat10"

                    echo "11. Attente du démarrage de Tomcat..."

                    for i in $(seq 1 12); do

                        if ssh -o StrictHostKeyChecking=no \
                            ${DEPLOY_USER}@${VM3} \
                            "systemctl is-active --quiet tomcat10"; then

                            echo "Tomcat VM3 = ACTIVE"
                            break
                        fi

                        echo "Tomcat VM3 pas encore prêt... tentative $i/12"
                        sleep 5

                        if [ "$i" -eq 12 ]; then
                            echo "ERREUR : Tomcat VM3 ne démarre pas !"
                            exit 1
                        fi

                    done

                    echo "PRODUCTION VM3 déployée avec succès."
                '''
            }
        }
    }


    /*
     * =========================================================
     * TEST PRODUCTION VM3
     * =========================================================
     */
    stage('Test PRODUCTION VM3') {
        steps {

            echo '=== TEST PRODUCTION VM3 ==='

            sh '''
                set -e

                echo "Test HTTP de l'application VM3..."

                HTTP_CODE=$(curl -s -o /dev/null \
                    -w "%{http_code}" \
                    --max-time 15 \
                    http://${VM3}:8080/${APP_NAME}/)

                echo "HTTP VM3 = ${HTTP_CODE}"

                if [ "$HTTP_CODE" != "200" ]; then

                    echo "======================================"
                    echo " ERREUR : PRODUCTION VM3 KO"
                    echo " HTTP CODE = ${HTTP_CODE}"
                    echo "======================================"

                    exit 1
                fi

                echo "======================================"
                echo " PRODUCTION VM3 OK"
                echo " HTTP = 200"
                echo "======================================"
            '''
        }
    }
}


/*
 * =============================================================
 * POST ACTIONS
 * =============================================================
 */
post {

    success {

        echo '======================================'
        echo '       CI/CD TERMINE AVEC SUCCES'
        echo '======================================'
        echo ' PRE-PROD VM2       : OK'
        echo ' TEST PRE-PROD      : HTTP 200'
        echo ' PRODUCTION VM3     : OK'
        echo ' TEST PRODUCTION    : HTTP 200'
        echo '======================================'
        echo ' Application déployée avec succès.'
        echo '======================================'
    }

    failure {

        echo '======================================'
        echo '           CI/CD ECHOUE'
        echo '======================================'
        echo ' Vérifiez le stage qui a échoué.'
        echo ' La production est déployée uniquement'
        echo ' si le test PRE-PROD est réussi.'
        echo '======================================'
    }
}
}
