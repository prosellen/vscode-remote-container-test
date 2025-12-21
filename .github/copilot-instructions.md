# BMAD PoC Workspace - Multi-Stack Development Container

# Context

We are testing the BMAD-Method for Spec-Driven Development (SDD). The goal of this initiative is to see if we can enable non-technical staff to built proof of concepts with the BMAD method.

To lower the barrier of entry, we are not going to force our users to install runtimes and frameworks. Instead, we opted to make use of VS Code Remote Development (https://code.visualstudio.com/docs/remote/remote-overview). Users only need to install VS Code locally and the "Remote - Containers" extension. All runtimes and frameworks will be provided inside a Docker Dev Container that runs on an Azure Virtual Machine.

## Goal

The goal of this project is to create a blueprint for Docker Dev Containers that run on an Azure VM.
The Dev Container should support multiple stacks (Node.js, Python, Java, etc.) and allow the user to select their desired stack as part of the BMAD Method. The container should be lightweight, easy to use, and provide all necessary tools and dependencies for the selected stack.

### Base Dev Container Image

Out of the box, the Dev Container will be a vanilla Ubuntu 24LTS container (matching the host system) with only basic tools installed (curl, git, bash, etc.).

### Stack Selection

As part of the BMAD-Method, the user will be advised which development stack would best serve their needs. They can then install one of several stacks (e.g. C#, Java, Node.js, Python) into the Dev Container using a simple script. Each stack comes with a predefined set of tools, libraries, and project structure (skeleton) to get started quickly.

### VM Access & Repo

- Users connect via VS Code "Remote-SSH" to the Azure VM.
- This repo is used to pre-provision each user's Dev Container on the VM.
- Each user runs their own isolated container on the VM.
- Users should have a minimal VS Code setup with required extensions (Remote-SSH, Remote-Containers).

## Architecture Overview

This is a **multi-stack development environment** that starts from a single base Dev Container image and applies the chosen stack via scripts and skeleton files. The architecture uses:
- **Docker Dev Containers**: Isolated development environments defined via `.devcontainer/` folder
- **Stack Selection via Scripts**: Users choose their stack (Node.js, Python, Java, C#) using `bootstrap/init-workspace.sh` or `.bmad-stack`/`.env`; the base image remains the same
- **Stack Skeletons**: Predefined project structures and files for each stack under `stacks/` directory
- **Bootstrap Script**: `bootstrap/init-workspace.sh` to initialize workspace with selected stack
- **Top-level .env**: Use a repo-level `.env` to set `BMAD_STACK` and related variables; Compose auto-loads it.

## Critical Files

- **[bootstrap/init-workspace.sh](bootstrap/init-workspace.sh)**: Initializes the workspace with the selected stack and writes `.bmad-stack`.
- **[bootstrap/select-stack.sh](bootstrap/select-stack.sh)**: Copies files from `stacks/${STACK}/` using `rsync --ignore-existing` (won't overwrite existing files).
- **[stacks/](stacks/)**: Contains skeleton files for supported stacks (node, python, java, csharp).
- Optional (planned Dev Container integration):
	- **[.devcontainer/devcontainer.json](.devcontainer/devcontainer.json)**: When present, runs stack selection before container build.
	- **[.devcontainer/compose.yaml](.devcontainer/compose.yaml)**: Builds from a single base image `Dockerfile.base`; stack applied via scripts.
	- **[.devcontainer/scripts/postCreate.sh](.devcontainer/scripts/postCreate.sh)** and **[.devcontainer/scripts/postStart.sh](.devcontainer/scripts/postStart.sh)**: Finalize and validate environment setup.
	- **[.devcontainer/scripts/doctor.sh](.devcontainer/scripts/doctor.sh)**: Validates environment setup.

## Key Conventions

- **Initialization is idempotent**: `.bmad-initialized` prevents re-copying skeleton files (delete to force re-init).
- **Stack skeletons present**: The `stacks/` directory is provided with minimal skeletons for `node`, `python`, `java`, and `csharp`.
- **Environment variable flow**: Host → top-level `.env` → Docker Compose → container environment.
- **Container user**: The container should run as the SSH user. Consider removing `remoteUser` in Dev Container configs and `USER` lines in Dockerfiles, or adjust to match your username.

## Onboarding Steps

1. Connect to the VM using VS Code "Remote-SSH".
2. Clone this repo into your home directory on the VM.
3. Set your desired stack via one of:
	 - `bash bootstrap/init-workspace.sh <node|python|java|csharp>` (creates `.bmad-stack`, resets `.bmad-initialized`)
	 - `echo "<stack>" > .bmad-stack`
	 - Add `BMAD_STACK=<stack>` to top-level `.env`
4. If using Dev Containers, rebuild to apply changes: VS Code → Command Palette → "Dev Containers: Rebuild Container".
5. If Dev Container scripts are present, `.devcontainer/scripts/postStart.sh` will run; check health via `bash .devcontainer/scripts/doctor.sh`.
6. Start developing inside your isolated container.

## Stack Selection

Priority for stack detection:
1. `BMAD_STACK` from top-level `.env`
2. `.bmad-stack` file in repo root
3. Default: `node`

Initialization copies skeleton files from `stacks/<stack>/` into the workspace (no overwrite), then writes `.bmad-initialized`.

## Stacks: Minimal Skeletons

Available under `stacks/` (users can add dependencies as needed):

- Node.js (`stacks/node`): `package.json`, `src/index.js` (hello-world starter)
- Python (`stacks/python`): `pyproject.toml` (optional), `src/app.py` (hello-world starter)
- Java (`stacks/java`): `pom.xml` (minimal Maven project), `src/main/java/App.java` (hello-world main)
- C# (`stacks/csharp`): `bmad-app.csproj` (minimal console app), `Program.cs` (hello-world main)

### Quick Try Commands

Run these directly from the repo root to test each skeleton:

```bash
# Node
node stacks/node/src/index.js

# Python
python stacks/python/src/app.py

# Java (compile then run)
javac stacks/java/src/main/java/App.java && \
  (cd stacks/java/src/main/java && java App)

# C# (requires .NET SDK)
dotnet run --project stacks/csharp/bmad-app.csproj
```

Note: The environment starts from a single base Dockerfile. Stack-specific tools and files are applied via the initialization scripts and skeletons.

## Rebuild & Reset

- To reset/reinitialize skeletons, delete `.bmad-initialized` and rebuild the container.
- To switch stacks, update `.bmad-stack` or `.env`, run `bootstrap/init-workspace.sh <stack>`, then rebuild container.

## Notes

- Resource limits (`BMAD_CPUS`, `BMAD_MEM_LIMIT`, `BMAD_PIDS_LIMIT`) are intentionally not documented yet.
- Ensure the container runs as your SSH user. Consider removing `remoteUser` in [devcontainer.json](.devcontainer/devcontainer.json) and `USER` lines in Dockerfiles, or adjust to match your username.