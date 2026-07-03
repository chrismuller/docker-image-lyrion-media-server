#!/bin/bash
docker push chrismuller007/lyrion-media-server:amd64-latest
docker push chrismuller007/lyrion-media-server:arm32v7-latest
docker push chrismuller007/lyrion-media-server:arm64v8-latest
docker manifest create \
chrismuller007/lyrion-media-server:latest \
--amend chrismuller007/lyrion-media-server:amd64-latest \
--amend chrismuller007/lyrion-media-server:arm32v7-latest \
--amend chrismuller007/lyrion-media-server:arm64v8-latest
docker manifest push chrismuller007/lyrion-media-server:latest
