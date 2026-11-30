
# Stage 1: Build
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS builder

WORKDIR /src

COPY cartservice.csproj ./
COPY protos/ ./protos/

RUN dotnet restore cartservice.csproj

COPY . .

RUN dotnet publish cartservice.csproj \
    --configuration Release \
    --output /app/publish \
    --no-restore


# Stage 2: Runtime
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime

WORKDIR /app

COPY --from=builder --chown=1000:1000 /app/publish/ ./

ENV ASPNETCORE_URLS=http://+:7070

USER 1000:1000

EXPOSE 7070

ENTRYPOINT ["dotnet", "cartservice.dll"]
