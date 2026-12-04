#!/bin/bash

# renovate: datasource=docker depName=ghcr.io/osscontainertools/kaniko
KANIKO_VERSION="v1.29.2"
KANIKO_IMAGE="gcr.io/kaniko-project/executor:${KANIKO_VERSION}"

LAUNCH_DIR=$(pwd); SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; cd $SCRIPT_DIR; cd ..; SCRIPT_PARENT_DIR=$(pwd);
cd $SCRIPT_PARENT_DIR

echo $(pwd)

REGISTRY_URL="https://index.docker.io/v1/"
AUTH=$(printf '%s' "$DOCKER_LOGIN:$DOCKER_PWD" | base64)
# Write the kaniko docker-auth config with restrictive perms (0600) and remove
# it on any exit — registry credentials must not linger world-readable on disk.
( umask 077 && printf '{"auths":{"%s":{"auth":"%s"}}}\n' "$REGISTRY_URL" "$AUTH" > config.json )
trap 'rm -f config.json' EXIT

docker image rm -f $DOCKER_LOGIN/spring-boot-demo:latest
# -v ~/.docker/config.json:/kaniko/.docker/config.json:ro
time docker run -ti --rm -v `pwd`:/workspace -v `pwd`/config.json:/kaniko/.docker/config.json:ro --env DOCKER_CONFIG=/kaniko/.docker "${KANIKO_IMAGE}" --verbosity INFO --cache=true --cache-ttl=168h --cache-repo $DOCKER_LOGIN/spring-boot-demo-cache --dockerfile Dockerfile.maven-host-m2-cache --context dir:///workspace/ --destination $DOCKER_LOGIN/spring-boot-demo
#time docker run -ti --rm -v `pwd`:/workspace -v `pwd`/config.json:/kaniko/.docker/config.json:ro --env DOCKER_CONFIG=/kaniko/.docker "${KANIKO_IMAGE}" --verbosity DEBUG --dockerfile Dockerfile.maven-host-m2-cache --context dir:///workspace/ --no-push
#docker run -m500M --name spring-boot-demo -p 8080:8080 -p 8181:8081 -p 8778:8778 spring-boot-demo:latest

cd $LAUNCH_DIR
