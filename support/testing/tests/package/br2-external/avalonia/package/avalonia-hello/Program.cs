using System;
using System.Reflection;
using System.Runtime.InteropServices;
using Avalonia;
using Avalonia.Controls;
using Avalonia.Controls.ApplicationLifetimes;
using Avalonia.Layout;
using Avalonia.Media;
using Avalonia.Media.Imaging;
using Avalonia.Themes.Fluent;
using Avalonia.Threading;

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
            // Solid background, checked in the framebuffer by the test
            Background = new SolidColorBrush(Color.FromRgb(0x20, 0x50, 0xa0)),
            Child = text,
        };
        if (ApplicationLifetime is ISingleViewApplicationLifetime lifetime)
            lifetime.MainView = view;

        view.Loaded += (_, _) => DispatcherTimer.RunOnce(() =>
        {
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
        }, TimeSpan.FromSeconds(1));
        base.OnFrameworkInitializationCompleted();
    }
}

static class Program
{
    static int Main(string[] args) =>
        AppBuilder.Configure<App>()
            .UseSkia()
            .WithInterFont()
            // There are no system fonts: Inter is the default font
            .With(new FontManagerOptions { DefaultFamilyName = "fonts:Inter#Inter" })
            .UseHarfBuzz()
            .StartLinuxFbDev(args, scaling: 1);
}
