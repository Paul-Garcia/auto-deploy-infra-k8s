# Whanos Infrastructure Project

This repository contains the complete infrastructure for the Whanos project, a DevOps automation platform that provides:

- **Multi-language Docker images** (base and standalone) for C, Java, JavaScript, Python, and Befunge
- **Jenkins CI/CD pipeline** with automatic project linking and deployment
- **Kubernetes cluster** with multi-node support and external access
- **Ansible deployment automation** for complete infrastructure provisioning

## Project Structure

```
├── images/                    # Docker images for supported languages
│   ├── c/                    # C language images
│   ├── java/                 # Java language images
│   ├── javascript/           # JavaScript/Node.js images
│   ├── python/               # Python language images
│   └── befunge/              # Befunge esolang images
├── docs/                     # Documentation
├── ansible/                  # Ansible playbooks and configuration
├── jenkins/                  # Jenkins configuration and scripts
├── kubernetes/               # Kubernetes manifests and configuration
├── scripts/                  # Helper scripts and utilities
└── README.md                 # This file
```

## Quick Start

### Option 1: Local Development (Recommended for Testing)
```bash
# Start local infrastructure using Docker
./scripts/start-local.sh

# Access Jenkins at http://localhost:8081
# Login with admin/admin
```

### Option 2: Production Deployment
1. **Set up servers**: Configure real Ubuntu servers
2. **Update inventory**: Edit `ansible/inventory/hosts` with your server IPs
3. **Deploy infrastructure**: `./scripts/deploy.sh`
4. **Access Jenkins**: Navigate to your Jenkins URL and login with admin credentials
5. **Link a project**: Use the "link-project" job with your repository URL

> **Note**: The local development setup uses Docker containers to simulate the infrastructure. For production, use real servers with the Ansible deployment.

## Features

### Supported Languages
- **C**: Compilation-based deployment
- **Java**: Maven/Gradle build support
- **JavaScript**: Node.js and npm support
- **Python**: pip and virtual environment support
- **Befunge**: Esolang interpreter support

### Jenkins Features
- Automatic project detection and linking
- Private repository support
- Multi-branch pipeline support
- Automatic Docker image building
- Kubernetes deployment automation

### Kubernetes Features
- Multi-node cluster (minimum 2 nodes)
- External service access
- Resource management
- Automatic scaling
- Health monitoring

## Documentation

See the `docs/` directory for detailed documentation on:
- Infrastructure setup and configuration
- Docker image specifications
- Jenkins job configuration
- Kubernetes deployment strategies
- Troubleshooting guides

## Deployment

The entire infrastructure can be deployed using Ansible with a single command. See `ansible/README.md` for detailed deployment instructions.

## License

This project is part of an educational DevOps course.
