FROM --platform=$BUILDPLATFORM mcr.microsoft.com/dotnet/sdk:10.0 AS build-env
WORKDIR /App

COPY . ./
ARG TARGETARCH
RUN dotnet restore -a $TARGETARCH
RUN dotnet publish CarCareTracker.csproj -a $TARGETARCH -c Release -o out

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /App
# Create user/group if they don't exist (UID/GID 1000 is common)
RUN (getent group 1000 || groupadd --gid 1000 appgroup) && \
    (getent passwd 1000 || useradd --uid 1000 --gid 1000 --create-home appuser) && \
    mkdir -p /home/appuser/.aspnet/DataProtection-Keys && \
    chown -R 1000:1000 /home/appuser && \
    chown -R 1000:1000 /App
COPY --from=build-env --chown=1000:1000 /App/out .
EXPOSE 8080
USER 1000
CMD ["./CarCareTracker"]
