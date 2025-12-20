# BMAD PoC Workspace - Multi-Stack Development Container

# Conetxt

We are testing the BMAD-Method for Spec-Driven Development (SDD). The goal of this initiative is to see if we can enable non-technical staff to built proof of concepts with the BMAD method.

To lower the barrier of entry, we are not going to force our users to install runtimes and frameworks. Instead, we opted to make use of VS Code Remote Development (https://code.visualstudio.com/docs/remote/remote-overview). Users only need to install VS Code locally and the "Remote - Containers" extension. All runtimes and frameworks will be provided inside a Docker Dev Container that runs on an Azure Virtual Machine.

## Goal

The goal of this project is to create a blueprint for Docker Dev Containers that run on an Azure VM.
The Dev Container should support multiple stacks (Node.js, Python, Java, etc.) and allow the user to select their desired stack as part of the BMAD Method. The container should be lightweight, easy to use, and provide all necessary tools and dependencies for the selected stack.

### Base Dev Contiainer Container Image

Out of the box, the Dev Container will be a vanilla Ubuntu 24LTS container (matching the host system) with only basic tools installed (curl, git, bash, etc.).

### Stack Selection

As part of the BMAD-Method, the user will be adviced which development stack would best serve his needs. He/she can then install one of several stacks (e.g. C#, Java, Node.js, Python, etc.) into the Dev Container using a simple script. Each stack will come with a predefined set of tools, libraries, and project structure (skeleton) to get started quickly.

### Selecting / Switching Stacks

The user can select or switch stacks by running the bootstrap script with the desired stack as argument. For example, to switch to the Python stack, the user would run:

```bash
bash bootstrap/init-workspace.sh python
```

Switching stacks will copy the relevant skeleton files into the workspace and install necessary dependencies. Existing files will not be overwritten to prevent data loss.

## Architecture Overview

This is a **multi-stack development environment** that dynamically switches between Node.js, Python, and Java stacks using VS Code Dev Containers. The architecture uses:
- **Docker Dev Containers**: Isolated development environments defined via `.devcontainer/` folder
- **Dynamic Stack Selection**: Users can choose their stack (e.g. Node.js, Python, Java) via scripts before or during their development session
- **Stack Skeletons**: Predefined project structures and files for each stack under `stacks/` directory
- **Bootstrap Script**: `bootstrap/init-workspace.sh` to initialize workspace with selected stack
- **Resource controls**: Container limits are configurable via `BMAD_CPUS`, `BMAD_MEM_LIMIT`, and `BMAD_PIDS_LIMIT` environment variables

## Critical Files

- **[.devcontainer/devcontainer.json](.devcontainer/devcontainer.json)**: Uses `initializeCommand` to run stack selection BEFORE container build
- **[.devcontainer/compose.yaml](.devcontainer/compose.yaml)**: References `Dockerfile.${BMAD_STACK:-node}` dynamically
- **[bootstrap/select-stack.sh](bootstrap/select-stack.sh)**: Copies files from `stacks/${STACK}/` using `rsync --ignore-existing` (won't overwrite)
- **[.devcontainer/scripts/postCreate.sh](.devcontainer/scripts/postCreate.sh)**: Runs after container creation to finalize setup
- **[.devcontainer/scripts/doctor.sh](.devcontainer/scripts/doctor.sh)**: Validates environment setup and resource limits
- **[stacks/](stacks/)**: Contains skeleton files for each supported stack (node, python, java)
- **[bootstrap/init-workspace.sh](bootstrap/init-workspace.sh)**: Initializes workspace with selected stack (called manually)
- **[.devcontainer/scripts/postStart.sh](.devcontainer/scripts/postStart.sh)**: Runs after container start 

## Key Conventions

- **Initialization is idempotent**: `.bmad-initialized` prevents re-copying skeleton files (delete to force re-init)
- **Stack skeletons expected**: Code references `stacks/` directory that doesn't exist yet - create `stacks/{node,python,java}/` with starter files
- **Environment variable flow**: Host → `.devcontainer/.env` → Docker Compose → container environment

## Development Commands

```bash
# Check environment setup
bash .devcontainer/scripts/doctor.sh

# Resource limits (set before container build)
export BMAD_CPUS=2.0
export BMAD_MEM_LIMIT=4g
export BMAD_PIDS_LIMIT=1024
```