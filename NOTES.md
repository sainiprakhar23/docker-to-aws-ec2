# Exam quick revision

- EC2: virtual server in AWS.
- AMI: template used to launch an EC2 instance.
- Key pair: public/private key pair used for SSH authentication.
- Security Group: stateful virtual firewall controlling instance traffic.
- Port 22: SSH administration.
- Port 80: HTTP website traffic.
- Nginx: web server serving static files.
- Dockerfile: instructions to build an image.
- Docker image: packaged template containing the app and its required files.
- Container: running instance of an image.
- Docker Hub: registry for storing and distributing images.
- `-p 80:80`: publish host port 80 to container port 80.
- `--restart unless-stopped`: restart container automatically unless explicitly stopped.
- `docker pull`: download an image from a registry.
- `docker push`: upload an image to a registry.
- EBS: persistent block storage for EC2.
- VPC: logically isolated virtual network in AWS.

Key comparison: Direct deployment copies website files to host Nginx's document root. Docker deployment packages website files into an image and runs Nginx inside a container. In both methods EC2 is the compute host and the EC2 Security Group must allow inbound HTTP traffic.
