# Preparation de VM1 - Jenkins

Cette procedure suppose une VM1 Ubuntu Server 22.04/24.04 avec une adresse IP fixe.
Remplacer `JENKINS_VM_IP`, `TOMCAT_VM_IP` et `ADMIN_IP` par les valeurs de votre architecture.

## 1. Preparer le systeme

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y ca-certificates curl gnupg git unzip openssh-client ufw fontconfig

# Java 21 est necessaire pour compiler ce projet.
sudo apt install -y openjdk-21-jdk
java -version
```

Creer un compte administrateur nominatif et interdire l'administration SSH directe par root :

```bash
sudo adduser devops
sudo usermod -aG sudo devops
sudo install -d -m 700 /home/devops/.ssh
# Ajouter la cle publique de l'administrateur dans authorized_keys.
sudo nano /home/devops/.ssh/authorized_keys
sudo chown -R devops:devops /home/devops/.ssh
sudo chmod 600 /home/devops/.ssh/authorized_keys
```

## 2. Installer Jenkins

Vous avez deja telecharge la cle `jenkins.io-2026.key` dans `~/Telechargements`.
Depuis le terminal ou vous voyez l'invite `root@...#`, executez :

```bash
install -d -m 755 /etc/apt/keyrings
install -m 644 '/home/hery/Téléchargements/jenkins.io-2026.key' \
  /etc/apt/keyrings/jenkins-keyring.asc

echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" \
  > /etc/apt/sources.list.d/jenkins.list

apt update
apt install -y jenkins
systemctl enable --now jenkins
systemctl status jenkins --no-pager
```

Si vous n'etes pas root, ajoutez `sudo` devant les commandes qui modifient `/etc` ou installent un paquet.
Le chemin `/home/hery/Téléchargements` doit correspondre au nom de votre utilisateur Linux.

Recuperer le mot de passe initial :

```bash
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

Ouvrir `http://JENKINS_VM_IP:8080`, terminer l'assistant et installer au minimum les plugins :

- Pipeline
- Git
- SSH Agent
- JUnit
- Workspace Cleanup

Pour un vrai environnement, placer Jenkins derriere HTTPS avec un reverse proxy et ne pas exposer le port 8080 a Internet.

## 3. Configurer les outils globaux

Dans `Manage Jenkins > Tools` :

- JDK : nom exact `JDK-21`, installation `/usr/lib/jvm/java-21-openjdk-amd64`
- Maven : nom exact `Maven-3.9`, laisser Jenkins installer Maven 3.9.x

Le `Jenkinsfile` du projet utilise ces deux noms.

## 4. Configurer la cle de deploiement

Sur VM1, generer une cle dediee au compte Jenkins, sans phrase secrete dans le pipeline :

```bash
sudo -u jenkins mkdir -p /var/lib/jenkins/.ssh
sudo -u jenkins ssh-keygen -t ed25519 \
  -f /var/lib/jenkins/.ssh/tomcat_deploy_ed25519 \
  -C jenkins-tomcat-deploy
sudo cat /var/lib/jenkins/.ssh/tomcat_deploy_ed25519.pub
```

Sur la VM Tomcat, ajouter cette cle au compte `deploy`. Le compte doit pouvoir remplacer le WAR et redemarrer Tomcat uniquement via une regle sudo dediee :

```bash
sudo visudo -f /etc/sudoers.d/tomcat-deploy
```

Contenu recommande :

```text
deploy ALL=(root) NOPASSWD: /usr/bin/install -o tomcat -g tomcat -m 0644 /tmp/GestionSalleDeClasse.war /var/lib/tomcat/webapps/GestionSalleDeClasse.war, /bin/systemctl restart tomcat
```

Dans `Manage Jenkins > Credentials > System > Global credentials` :

- Kind : `SSH Username with private key`
- ID : `tomcat-deploy-key`
- Username : `deploy`
- Private key : contenu de `/var/lib/jenkins/.ssh/tomcat_deploy_ed25519`

Ajouter aussi l'empreinte SSH de la VM Tomcat au fichier known_hosts de Jenkins, apres verification de l'empreinte par un canal de confiance :

```bash
sudo -u jenkins ssh-keyscan -H TOMCAT_VM_IP | sudo -u jenkins tee -a /var/lib/jenkins/.ssh/known_hosts
```

## 5. Pare-feu de VM1

Autoriser SSH uniquement depuis le reseau d'administration et Jenkins uniquement depuis ce reseau :

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from ADMIN_IP to any port 22 proto tcp
sudo ufw allow from ADMIN_IP to any port 8080 proto tcp
sudo ufw enable
sudo ufw status verbose
```

Le flux sortant VM1 vers la VM Tomcat doit autoriser TCP/22. Le webhook Git, si utilise, doit atteindre VM1 en HTTPS (generalement via un reverse proxy sur TCP/443).

## 6. Creer le job Jenkins

1. Le projet doit etre pousse dans un depot Git accessible par Jenkins.
2. `New Item` > `Pipeline` ou `Multibranch Pipeline`.
3. Pour un Pipeline simple : configurer SCM Git et choisir `Jenkinsfile` depuis SCM.
4. Lancer une premiere build avec `DEPLOY=false`.
5. Verifier l'archive `target/GestionSalleDeClasse.war`.
6. Lancer ensuite avec `DEPLOY=true`, `DEPLOY_HOST=TOMCAT_VM_IP` et `DEPLOY_USER=deploy`.

Le pipeline execute `mvn -B clean test package`. Le build actuel passe, mais le projet ne contient pas encore de tests unitaires : Jenkins affichera donc `No tests to run` jusqu'a leur ajout.

## 7. Controle post-deploiement

Depuis un poste autorise :

```bash
curl -I http://TOMCAT_VM_IP:8080/GestionSalleDeClasse/
```

La configuration PostgreSQL reste a adapter sur la VM Tomcat : `hibernate.cfg.xml` pointe actuellement vers PostgreSQL local IPv6 (`::1`). Ne pas mettre de mot de passe PostgreSQL dans le Jenkinsfile ou dans le depot Git.
