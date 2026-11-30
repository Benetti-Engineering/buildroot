using System.Reflection;
using System.Runtime.InteropServices;

var app = WebApplication.CreateBuilder(args).Build();

app.MapGet("/", () => "Hello from ASP.NET Core");

// JSON response and route parameter
app.MapGet("/add/{a:int}/{b:int}", (int a, int b) => new { sum = a + b });

// Version of the ASP.NET Core and .NET runtimes in use
app.MapGet("/version", () =>
    typeof(WebApplication).Assembly
        .GetCustomAttribute<AssemblyInformationalVersionAttribute>()!
        .InformationalVersion.Split('+')[0]
    + " " + RuntimeInformation.FrameworkDescription
    + " " + typeof(WebApplication).Assembly.Location);

app.Run();
