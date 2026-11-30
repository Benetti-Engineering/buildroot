using System.Globalization;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;

// Exercises the runtime itself (JIT, GC, threads, P/Invoke) and the
// libraries that it loads at run time (ICU, OpenSSL).

Console.WriteLine($"Hello from .NET {Environment.Version} on {RuntimeInformation.RuntimeIdentifier}");

// P/Invoke into the C library
Console.WriteLine($"getpid: {(Native.getpid() == Environment.ProcessId ? "OK" : "FAIL")}");

// GC: many allocations, with references between objects
var nodes = new List<Node>();
for (int i = 0; i < 500_000; i++)
{
    var n = new Node(i);
    if (nodes.Count > 0)
        n.Next = nodes[i % nodes.Count];
    nodes.Add(n);
    if (nodes.Count > 50_000)
        nodes.RemoveRange(0, 25_000);
}
GC.Collect();
Console.WriteLine($"GC: {(GC.CollectionCount(0) > 0 ? "OK" : "FAIL")}");

// Threads, and loops that are hot enough to be compiled again by the
// tiered JIT
long total = 0;
Parallel.For(0, 4, i =>
{
    long sum = 0;
    for (int j = 0; j < 2_000_000; j++)
        sum += j % 7;
    Interlocked.Add(ref total, sum);
});
Console.WriteLine($"Threads: {total}");

// ICU: culture data is not available in the invariant mode
var it = CultureInfo.GetCultureInfo("it-IT");
Console.WriteLine($"ICU: {1234567.89.ToString("N2", it)} {it.DateTimeFormat.GetMonthName(12)}");

// OpenSSL
var hash = SHA256.HashData(Encoding.UTF8.GetBytes("Buildroot"));
Console.WriteLine($"SHA256: {Convert.ToHexString(hash).ToLowerInvariant()}");

sealed class Node(int value)
{
    public int Value = value;
    public Node? Next;
}

static partial class Native
{
    [LibraryImport("libc")]
    internal static partial int getpid();
}
