# Command Reference

## GitHub (run on your own computer)

```bash
git init
git add .
git commit -m "Add static website and EC2 deployment methods"
git branch -M main
git remote add origin https://github.com/<GITHUB_USERNAME>/docker-to-aws-ec2.git
git push -u origin main
```

If the remote already exists, do not add it a second time. Check it with `git remote -v`.

## Direct deployment on EC2 (Ubuntu)

```bash
sudo apt update
sudo apt install nginx git -y
sudo systemctl enable --now nginx
git clone https://github.com/<GITHUB_USERNAME>/docker-to-aws-ec2.git
cd docker-to-aws-ec2
sudo cp -r site/. /var/www/html/
sudo nginx -t
sudo systemctl reload nginx
```

## Docker deployment (build on your computer)

```bash
docker build -t aws-static-site:1.0 .
docker run --rm -d --name aws-static-site-test -p 8080:80 aws-static-site:1.0
# Test at http://localhost:8080
docker logs aws-static-site-test
docker stop aws-static-site-test
```

## Tag and push the image to Docker Hub (run on your computer)

Create a public Docker Hub repository named `aws-static-site` first.

```bash
docker login
docker tag aws-static-site:1.0 <DOCKERHUB_USERNAME>/aws-static-site:1.0
docker push <DOCKERHUB_USERNAME>/aws-static-site:1.0
```

Do not place a Docker Hub password or access token in this repository.

## Install Docker Engine on Ubuntu EC2

Use Docker's official instructions: https://docs.docker.com/engine/install/ubuntu/

Current apt-repository commands:

```bash
sudo apt update
sudo apt install ca-certificates curl -y
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

sudo tee /etc/apt/sources.list.d/docker.sources <<DOCKER_REPO_END
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
DOCKER_REPO_END

sudo apt update
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin -y
sudo systemctl enable --now docker
sudo docker run hello-world
```

Use `sudo docker ...` for this practical. Docker group membership effectively grants root-level privileges.

## Pull and run the image on EC2

```bash
sudo docker pull <DOCKERHUB_USERNAME>/aws-static-site:1.0
sudo docker run -d \
  --name aws-static-site \
  --restart unless-stopped \
  -p 80:80 \
  <DOCKERHUB_USERNAME>/aws-static-site:1.0

sudo docker ps
sudo docker logs aws-static-site
```

Open `http://<EC2_PUBLIC_IP>` in your browser. EC2 Security Group must allow inbound TCP port 80.

## Update the container after publishing a new image

```bash
sudo docker pull <DOCKERHUB_USERNAME>/aws-static-site:1.1
sudo docker stop aws-static-site
sudo docker rm aws-static-site
sudo docker run -d --name aws-static-site --restart unless-stopped -p 80:80 <DOCKERHUB_USERNAME>/aws-static-site:1.1
```

Use version tags such as `1.0` and `1.1` for repeatable releases.

## Docker Compose alternative (run on EC2 after cloning this repository)

```bash
cd docker-to-aws-ec2
sudo docker compose up -d --build
sudo docker compose ps
sudo docker compose logs
sudo docker compose down
```

## Troubleshooting

```bash
# EC2 / Nginx
sudo systemctl status nginx
sudo nginx -t
sudo ss -lntp

# Docker
sudo systemctl status docker
sudo docker ps -a
sudo docker images
sudo docker logs aws-static-site
sudo docker inspect aws-static-site

# Linux
pwd
ls -la
```
