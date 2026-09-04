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
            defaultValue: false,
            description: 'Deploy the WAR to the Tomcat VM after a successful build'
        )

        string(
            name: 'DEPLOY_HOST',
            defaultValue: '192.168.56.13',
            description: 'IP or DNS name of the Tomcat VM'
        )

        string(
            name: 'DEPLOY_USER',
            defaultValue: 'deploy',
            description: 'SSH user on the Tomcat VM'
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
                sh 'mvn -B clean test package'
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

        stage('Deploy to Tomcat') {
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
                        echo "Déploiement vers ${REMOTE}"
                        echo "WAR : ${WAR}"
                        echo "======================================"

                        scp "$WAR" "$REMOTE:/tmp/GestionSalleDeClasse.war"

                        ssh "$REMOTE" '
                            sudo install \
                                -o tomcat \
                                -g tomcat \
                                -m 0644 \
                                /tmp/GestionSalleDeClasse.war \
                                /var/lib/tomcat/webapps/GestionSalleDeClasse.war

                            sudo systemctl restart tomcat
                        '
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
    }
}
