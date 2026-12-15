// ReSharper disable StringLiteralTypo
var builder = DistributedApplication.CreateBuilder(args);

builder.AddDotnetProject("devicemanager", "../DeviceManager.Server/DeviceManager.Server.csproj")
    .WithHttpHealthCheck("/health");

builder.Build().Run();
