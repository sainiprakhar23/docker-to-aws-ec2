# Architecture Notes

## Method A — Direct deployment (no Docker)

Browser -> EC2 public IPv4 address -> EC2 Security Group (TCP 80) -> Ubuntu EC2 -> Nginx installed on the host -> `/var/www/html/index.html` and `style.css`.

GitHub is the source repository. EC2 clones the repository and copies `site/` into Nginx's document root.

## Method B — Docker image on EC2

Developer computer -> Docker build -> Docker image -> Docker Hub image registry -> EC2 pulls the image -> Docker container runs Nginx -> container port 80 is published on EC2 host port 80 -> Browser.

The Dockerfile uses `nginx:alpine` and copies `site/` into `/usr/share/nginx/html/` inside the image.

## Important distinctions

- EC2 is the virtual machine (compute host).
- Docker Engine runs on the EC2 host.
- An image is the packaged, read-only template.
- A container is a running instance of an image.
- Docker Hub is a registry that stores and distributes images.
- Nginx serves the HTML/CSS website.
- The AWS Security Group is a network firewall; Docker port publishing does not replace it.

## Security Group for this learning practical

| Protocol | Port | Source | Reason |
|---|---:|---|---|
| SSH | 22 | Your current public IP `/32` | Admin access |
| HTTP | 80 | `0.0.0.0/0` | Public website |

Add HTTPS 443 only when TLS/HTTPS is configured. Do not expose SSH to the whole internet for this practical.

## Avoid a port 80 conflict

If host Nginx is running, stop it before starting a Docker container with `-p 80:80`:

```bash
sudo systemctl disable --now nginx
```

To switch back to direct Nginx hosting:

```bash
sudo docker stop aws-static-site
sudo docker rm aws-static-site
sudo systemctl enable --now nginx
```
