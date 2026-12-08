using System;
using System.Linq;
using System.Runtime.InteropServices;
using System.Threading;
using System.Threading.Tasks;
using Avalonia;
using Avalonia.Controls;
using Avalonia.Controls.ApplicationLifetimes;
using Avalonia.Layout;
using Avalonia.Media;
using Avalonia.Media.Imaging;
using Avalonia.OpenGL;
using Avalonia.Rendering.SceneGraph;
using Avalonia.Skia;
using Avalonia.Themes.Fluent;
using SkiaSharp;

// Reports once how the view is rendered on the screen: with OpenGL ES
// (DRM output) or in software (framebuffer output). With OpenGL ES, the
// top right pixel of the screen surface is also read back from the GPU.
// The first rendering is the one of the screen: the view is rendered
// off-screen only once it is reported.
class Probe : Control
{
    static int reported;
    public static readonly TaskCompletionSource Reported =
        new(TaskCreationOptions.RunContinuationsAsynchronously);

    public override void Render(DrawingContext context) =>
        context.Custom(new Operation(new Rect(Bounds.Size)));

    class Operation : ICustomDrawOperation
    {
        public Operation(Rect bounds) => Bounds = bounds;
        public Rect Bounds { get; }
        public void Dispose() { }
        public bool Equals(ICustomDrawOperation? other) => false;
        public bool HitTest(Point p) => false;

        public void Render(ImmediateDrawingContext context)
        {
            if (context.TryGetFeature(typeof(ISkiaSharpApiLeaseFeature))
                    is not ISkiaSharpApiLeaseFeature feature ||
                Interlocked.Exchange(ref reported, 1) == 1)
                return;
            try
            {
                Report(feature);
            }
            finally
            {
                Reported.TrySetResult();
            }
        }

        static void Report(ISkiaSharpApiLeaseFeature feature)
        {
            using var lease = feature.Lease();
            if (lease.GrContext == null)
            {
                Console.WriteLine("Backend: software");
                return;
            }
            using (var api = lease.TryLeasePlatformGraphicsApi())
            {
                var backend = api?.Context is IGlContext gl ?
                    $"{gl.Version.Type} {gl.Version.Major}.{gl.Version.Minor} " +
                    gl.GlInterface.Renderer :
                    lease.GrContext.Backend.ToString();
                Console.WriteLine($"Backend: {backend}");
            }
            var x = lease.SkCanvas.DeviceClipBounds.Right - 1;
            var info = new SKImageInfo(1, 1, SKColorType.Bgra8888,
                                       SKAlphaType.Unpremul);
            var buf = Marshal.AllocHGlobal(4);
            var ok = lease.SkSurface?.ReadPixels(info, buf, 4, x, 0) == true;
            var px = Marshal.ReadInt32(buf);
            Marshal.FreeHGlobal(buf);
            Console.WriteLine(ok ? $"Screen: {px & 0xffffff:x6}" : "Screen: none");
        }
    }
}

class App : Application
{
    public override void Initialize()
    {
        Styles.Add(new FluentTheme());
    }

    public override void OnFrameworkInitializationCompleted()
    {
        var text = new TextBlock
        {
            Text = "Hello from Avalonia",
            FontSize = 32,
            Foreground = Brushes.White,
            HorizontalAlignment = HorizontalAlignment.Center,
            VerticalAlignment = VerticalAlignment.Center,
        };
        var view = new Border
        {
            // Solid background, checked on the screen by the test
            Background = new SolidColorBrush(Color.FromRgb(0x20, 0x50, 0xa0)),
            Child = new Panel { Children = { new Probe(), text } },
        };
        if (ApplicationLifetime is ISingleViewApplicationLifetime lifetime)
            lifetime.MainView = view;

        view.Loaded += async (_, _) =>
        {
            await Probe.Reported.Task;

            // Text layout and shaping with the embedded Inter font
            Console.WriteLine($"Text: {text.Bounds.Width > 100 && text.Bounds.Height > 20}");

            // Render the view off-screen with Skia, and read a pixel
            var size = new PixelSize((int)view.Bounds.Width, (int)view.Bounds.Height);
            using var bmp = new RenderTargetBitmap(size);
            bmp.Render(view);
            var buf = Marshal.AllocHGlobal(4);
            bmp.CopyPixels(new PixelRect(0, 0, 1, 1), buf, 4, 4);
            var px = Marshal.ReadInt32(buf);
            Marshal.FreeHGlobal(buf);
            Console.WriteLine($"Pixel: {px & 0xffffff:x6} {bmp.Format}");

            Console.WriteLine($"Avalonia {typeof(Application).Assembly.GetName().Version} " +
                $"rendered {size.Width}x{size.Height} on " +
                RuntimeInformation.RuntimeIdentifier);
        };
        base.OnFrameworkInitializationCompleted();
    }
}

static class Program
{
    // --drm: KMS/DRM output, rendered with OpenGL ES (GBM and EGL),
    // otherwise framebuffer output, rendered in software
    static int Main(string[] args)
    {
        var builder = AppBuilder.Configure<App>()
            .UseSkia()
            .WithInterFont()
            // There are no system fonts: Inter is the default font
            .With(new FontManagerOptions { DefaultFamilyName = "fonts:Inter#Inter" })
            .UseHarfBuzz();
        return args.Contains("--drm") ?
            builder.StartLinuxDrm(args, card: "/dev/dri/card0", scaling: 1) :
            builder.StartLinuxFbDev(args, scaling: 1);
    }
}
