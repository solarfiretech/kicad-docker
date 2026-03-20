# KiCad Docker on Windows with VcXsrv

This setup builds a Docker image for the current stable KiCad release and runs the KiCad GUI on Windows using VcXsrv as the X server.

## Overview

- KiCad runs in a Linux container
- VcXsrv runs on Windows and displays the KiCad GUI
- `C:\workspace\Projects` is mounted into the container as `/projects`
- Save KiCad projects under `/projects` inside the container to persist them on the Windows host

## Prerequisites

Install the following on Windows:

- Docker Desktop
- VcXsrv
- PowerShell

Ensure this host folder exists:

```powershell
New-Item -ItemType Directory -Force C:\workspace\Projects | Out-Null
````

## Project Files

Create a working folder such as:

```text
C:\workspace\docker\kicad
```

Place these files in that folder:

* `Dockerfile`
* `compose.yaml`

## Build the KiCad Container

Open PowerShell and run:

```powershell
Set-Location C:\workspace\docker\kicad
docker compose build --no-cache
```

If the build completes successfully, the image is ready to run.

## Install and Start VcXsrv

### Install VcXsrv

Install VcXsrv on Windows.
- Windows installer: https://github.com/marchaesen/vcxsrv/releases
- Download and install vcxsrv-xx.xx.xx.x.installer.exe

### Start VcXsrv

Launch **XLaunch** and use these settings:

1. Select **Multiple windows**
2. Select **Start no client**
3. Check **Disable access control**
4. Leave the remaining settings at their defaults
5. Finish the wizard to start VcXsrv

### Verify VcXsrv is Listening

In PowerShell, verify that VcXsrv is listening on port 6000:

```powershell
netstat -ano | findstr :6000
```

You should see a listener on TCP port 6000.

If nothing is listening on port 6000, KiCad will not be able to open its GUI.

## Start the KiCad Container

From the project folder, run:

```powershell
Set-Location C:\workspace\docker\kicad
docker compose up
```

If VcXsrv is running and reachable, the KiCad window should open on the Windows desktop.

## Project Volume Mount

The compose file mounts this Windows folder:

```text
C:\workspace\Projects
```

to this container path:

```text
/projects
```

When using KiCad inside the container, save projects under:

```text
/projects
```

Example:

```text
/projects/MyBoard/MyBoard.kicad_pro
```

This will appear on Windows as:

```text
C:\workspace\Projects\MyBoard\MyBoard.kicad_pro
```

## Stop the KiCad Container

To stop the running container:

* Press `Ctrl+C` in the PowerShell window running `docker compose up`

Then remove the stopped container:

```powershell
docker compose down
```

## Troubleshooting

### Error: `Unable to initialize GTK+, is DISPLAY set properly?`

This means the container cannot reach the Windows X server.

Check the following:

* VcXsrv is running
* VcXsrv was started with **Disable access control**
* VcXsrv is listening on port 6000
* Windows Firewall is not blocking VcXsrv or Docker Desktop traffic

### Test X Server Connectivity from the Container

Run this command:

```powershell
docker compose run --rm --entrypoint bash kicad -lc "timeout 5 bash -c '</dev/tcp/host.docker.internal/6000' && echo X11_OK || echo X11_FAILED"
```

Interpretation:

* `X11_OK` means the container can reach the X server
* `X11_FAILED` means the X server is not reachable from the container

### Rendering Issues

If KiCad opens but rendering is unstable or blank, keep this environment variable in `compose.yaml`:

```yaml
LIBGL_ALWAYS_SOFTWARE: "1"
```

## Typical Startup Sequence

Use this sequence each time:

1. Start VcXsrv with XLaunch
2. Confirm port 6000 is listening
3. Start the container with `docker compose up`

## Example Commands

### Build

```powershell
Set-Location C:\workspace\docker\kicad
docker compose build --no-cache
```

### Run

```powershell
Set-Location C:\workspace\docker\kicad
docker compose up
```

### Stop

```powershell
docker compose down
```
