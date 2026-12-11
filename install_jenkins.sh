
#!/usr/bin/env bash

set -e



sudo apt update

sudo apt install -y fontconfig openjdk-21-jre wget ca-certificates



sudo install -d -m 0755 /etc/apt/keyrings

sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key

echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null



sudo apt update

sudo apt install -y jenkins



sudo usermod -aG docker jenkins

sudo systemctl daemon-reload

sudo systemctl enable --now jenkins

sudo systemctl status jenkins --no-pager



echo "=== Initial Admin Password ==="

sudo cat /var/lib/jenkins/secrets/initialAdminPassword

