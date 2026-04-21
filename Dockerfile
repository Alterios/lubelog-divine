FROM --platform=$BUILDPLATFORM mcr.microsoft.com/dotnet/sdk:10.0 AS build-env
WORKDIR /App

COPY . ./
ARG TARGETARCH
RUN dotnet restore -a $TARGETARCH
RUN dotnet publish CarCareTracker.csproj -a $TARGETARCH -c Release -o out

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /App
RUN addgroup --system --gid 1000 appgroup && \
    adduser --system --uid 1000 --ingroup appgroup --home /home/appuser appuser && \
    mkdir -p /home/appuser/.aspnet/DataProtection-Keys && \
    chown -R appuser:appgroup /home/appuser && \
    chown -R appuser:appgroup /App
COPY --from=build-env --chown=appuser:appgroup /App/out .
EXPOSE 8080
USER appuser
CMD ["./CarCareTracker"]
