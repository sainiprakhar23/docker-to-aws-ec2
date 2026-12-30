# Docker to AWS EC2

A beginner-friendly practical repository showing **two ways to deploy the same HTML/CSS website on an AWS EC2 Ubuntu instance**:

1. **Direct deployment:** install Nginx on Ubuntu EC2 and copy the website files into Nginx's web root. No Docker required.
2. **Docker deployment:** build a Docker image, push it to Docker Hub, pull it onto EC2, and run an Nginx container.

The second method is the Docker-to-AWS workflow and is the recommended route after you understand the direct method.

## Project structure

```text
docker-to-aws-ec2/
├── README.md
├── Dockerfile
├── compose.yaml
├── .dockerignore
├── .gitignore
├── commands.md
├── NOTES.md
├── architecture/
│   └── architecture.md
└── site/
    ├── index.html
    └── style.css
```

## 1. Requirements

- AWS account with permission to launch EC2 instances.
- Ubuntu EC2 instance. Check the AWS console's current Free Tier/credit eligibility and estimated charges before launching.
- GitHub account.
- Docker Desktop or Docker Engine on your computer for local build/test and Docker Hub push.
- Docker Hub account and a public image repository for the simple pull workflow.

## 2. AWS resources and settings

In the EC2 console, choose an Ubuntu LTS AMI and an instance type that your account currently marks as eligible. Do not assume a particular instance type or every attached resource is free.

For this learning setup, use the default VPC and create/select a Security Group with:

| Type | Port | Source | Purpose |
|---|---:|---|---|
| SSH | 22 | My IP | Connect to the server |
| HTTP | 80 | Anywhere IPv4 (`0.0.0.0/0`) | Let visitors open the website |

Create and download a key pair. Keep the private `.pem` file safe and outside this repository. Never commit it to GitHub.

## 3. Upload this project to GitHub

Create a GitHub repository named `docker-to-aws-ec2`. From this project directory, run:

```bash
git init
git add .
git commit -m "Add static site and EC2 deployment methods"
git branch -M main
git remote add origin https://github.com/<GITHUB_USERNAME>/docker-to-aws-ec2.git
git push -u origin main
```

Replace `<GITHUB_USERNAME>` with your GitHub username. If you already configured `origin`, do not add it again.

## Method A — Deploy directly to EC2 (no Docker)

This method teaches the basic EC2 + Linux + web-server deployment flow.

### A1. Connect to EC2

From PowerShell or a terminal on your computer:

```bash
ssh -i "/path/to/your-key.pem" ubuntu@<EC2_PUBLIC_IP>
```

Use your actual private-key path and the public IPv4 address shown in the EC2 console.

### A2. Install Nginx and Git on EC2

```bash
sudo apt update
sudo apt install nginx git -y
sudo systemctl enable --now nginx
sudo systemctl status nginx
```

### A3. Clone the repository and copy the site

```bash
git clone https://github.com/<GITHUB_USERNAME>/docker-to-aws-ec2.git
cd docker-to-aws-ec2
sudo cp -r site/. /var/www/html/
sudo nginx -t
sudo systemctl reload nginx
```

### A4. Verify

Open `http://<EC2_PUBLIC_IP>` in your browser. You should see the site in `site/index.html`.

### A5. Update the direct deployment

After pushing changes to GitHub:

```bash
cd ~/docker-to-aws-ec2
git pull origin main
sudo cp -r site/. /var/www/html/
sudo nginx -t
sudo systemctl reload nginx
```

## Method B — Build with Docker, then deploy the image to EC2

This method introduces Dockerfile, image, container, registry, port mapping, and remote deployment.

### B1. Build and test locally on your computer

Run these commands from the repository root (the directory containing `Dockerfile`):

```bash
docker build -t aws-static-site:1.0 .
docker run -d --name aws-static-site-test -p 8080:80 aws-static-site:1.0
```

Open `http://localhost:8080`. The left side of `8080:80` is your computer's host port; the right side is Nginx's port inside the container.

Check logs and remove the test container:

```bash
docker logs aws-static-site-test
docker stop aws-static-site-test
docker rm aws-static-site-test
```

### B2. Push the image to Docker Hub

Create a **public** Docker Hub repository named `aws-static-site`. Then run on your computer:

```bash
docker login
docker tag aws-static-site:1.0 <DOCKERHUB_USERNAME>/aws-static-site:1.0
docker push <DOCKERHUB_USERNAME>/aws-static-site:1.0
```

Replace `<DOCKERHUB_USERNAME>` with your Docker Hub username. The tag gives the image its registry name and version. Do not store your Docker Hub password or access token in GitHub.

### B3. Connect to EC2 and install Docker Engine

Connect using SSH as in Method A. Follow Docker's official Ubuntu installation instructions:

https://docs.docker.com/engine/install/ubuntu/

The current apt-repository installation commands are also recorded in [`commands.md`](commands.md).

Verify Docker:

```bash
sudo systemctl status docker
sudo docker run hello-world
```

### B4. Pull the image and run a container on EC2

```bash
sudo docker pull <DOCKERHUB_USERNAME>/aws-static-site:1.0
sudo docker run -d \
  --name aws-static-site \
  --restart unless-stopped \
  -p 80:80 \
  <DOCKERHUB_USERNAME>/aws-static-site:1.0
```

Verify:

```bash
sudo docker ps
sudo docker logs aws-static-site
```

Open `http://<EC2_PUBLIC_IP>`. The EC2 Security Group must allow inbound HTTP on TCP port 80.

### B5. Update the Docker deployment

Build and push a new version locally, for example `1.1`, then on EC2:

```bash
sudo docker pull <DOCKERHUB_USERNAME>/aws-static-site:1.1
sudo docker stop aws-static-site
sudo docker rm aws-static-site
sudo docker run -d --name aws-static-site --restart unless-stopped -p 80:80 <DOCKERHUB_USERNAME>/aws-static-site:1.1
```

## Optional — use Docker Compose on EC2

This repository includes `compose.yaml`. To build and run the service from the cloned repository on EC2:

```bash
cd ~/docker-to-aws-ec2
sudo docker compose up -d --build
sudo docker compose ps
sudo docker compose logs
```

Stop it with `sudo docker compose down`.

Use either the Docker Hub pull/run method or the Compose build method for a given run. Do not try to run two services that both bind host port 80.

## Method comparison

| Point | Direct on EC2 | Docker on EC2 |
|---|---|---|
| Install on EC2 | Nginx + Git | Docker Engine |
| Deployment unit | Website files | Docker image/container |
| Runtime web server | Host Nginx | Nginx inside container |
| Registry needed | No | Docker Hub in this workflow |
| Port mapping | Host Nginx listens on 80 | `-p 80:80` publishes container port |
| Portability | More manual setup on another server | Same image can run on compatible Docker hosts |
| Complexity | Lower | Higher, but teaches container deployment |

## Important: do not run both web servers on host port 80 at once

If you used Method A first, host Nginx will normally occupy port 80. Before running the Docker container with `-p 80:80`, stop host Nginx:

```bash
sudo systemctl disable --now nginx
```

To switch back to Method A:

```bash
sudo docker stop aws-static-site
sudo docker rm aws-static-site
sudo systemctl enable --now nginx
```

## Troubleshooting

- **Browser cannot connect:** check EC2 is running, the public IP is correct, and inbound TCP 80 is allowed.
- **SSH timeout:** check inbound TCP 22 is restricted to your current IP and that the instance has a reachable public address/route.
- **Docker says port is already allocated:** host Nginx or another container is already using port 80. Stop that service/container or choose another host port.
- **Image pull denied:** verify Docker Hub username, repository name, image tag, and visibility.
- **Container exits:** inspect `sudo docker ps -a` and `sudo docker logs aws-static-site`.

## Cleanup and cost control

When finished, terminate the EC2 instance if you no longer need it. Check for leftover EBS volumes, snapshots, Elastic IPs, load balancers, NAT Gateways, or other billable resources. Stopping an instance does not necessarily remove charges for attached storage or other resources. Check your AWS Billing dashboard and the pricing/Free Tier terms that apply to your account.

## Practical result

The same static website can be hosted in two ways:

- Directly using Nginx installed on the Ubuntu EC2 host.
- Inside a Docker container running on the Ubuntu EC2 host.

## References

- AWS EC2 User Guide: https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/EC2_GetStarted.html
- Docker Engine on Ubuntu: https://docs.docker.com/engine/install/ubuntu/
- Docker `run` reference: https://docs.docker.com/reference/cli/docker/container/run/
- Docker Compose: https://docs.docker.com/compose/
