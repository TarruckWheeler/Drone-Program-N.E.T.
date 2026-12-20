# Drone Program N.E.T.

This repository contains a Bash script that generates a .NET solution for drone software development. The generated projects contain template code. **Do not use them to control an aircraft.**

## Generate the solution

Use Git Bash on Windows with Git, a .NET SDK that includes the WPF template, and access to NuGet. The desktop project uses [Windows Presentation Foundation](https://learn.microsoft.com/en-us/dotnet/desktop/wpf/overview/).

```bash
git clone https://github.com/TarruckWheeler/Drone-Program-N.E.T..git drone-program
cd drone-program
bash setup.sh
dotnet build
dotnet test
```

Run setup once in a clean checkout. It writes projects into this repository and adds project references and NuGet packages. It takes no arguments and performs no GitHub operations. If a command fails, review its output and any partially generated files before retrying.

## Generated projects

| Directory | Purpose |
| --- | --- |
| `src/DroneCore` | Class library with folders for models, controllers, communication and flight control |
| `src/DroneUI` | WPF desktop application |
| `src/DroneAPI` | ASP.NET Core web API |
| `tests/DroneCore.Tests` | xUnit tests for the core library |
| `tests/Integration.Tests` | xUnit tests referencing the core library and API |

Run the desktop template with `dotnet run --project src/DroneUI` or the API template with `dotnet run --project src/DroneAPI`. Run just the core tests with `dotnet test tests/DroneCore.Tests`.

Run `bash tests/test_setup.sh` to check how the script handles failed commands using a simulated .NET CLI. Run the build and test commands above on Windows to validate the actual templates.

## Planned work

The project aims to support MAVLink, serial and network communication, telemetry, mission planning, geofencing and emergency procedures. The setup script only creates the development structure. Flight logic, hardware integration and safety validation remain future work.

## Contributing

Open an issue for bugs or feature proposals. Develop changes on a branch and include test results in your pull request.

## Acknowledgments

Thanks to the MAVLink, .NET and drone development communities.

## License

[MIT](LICENSE)
