// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class DeutschlandKrankenversichertennummerReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "A123456780";
        if (DeutschlandKrankenversichertennummer.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(DeutschlandKrankenversichertennummer.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(DeutschlandKrankenversichertennummerError error) => error switch
        {
                DeutschlandKrankenversichertennummerError.Characters => "This number contains characters that are not allowed.",
                DeutschlandKrankenversichertennummerError.Length => "This number has the wrong number of characters.",
                DeutschlandKrankenversichertennummerError.Checksum => "This number looks mistyped: its check digit does not match.",
                DeutschlandKrankenversichertennummerError.Date => "The date of birth in this number is not a real date.",
                DeutschlandKrankenversichertennummerError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = DeutschlandKrankenversichertennummer.Validate("\u00a7123456780");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(DeutschlandKrankenversichertennummer id) => $"stored {id.Value.Length} characters";

        var id = DeutschlandKrankenversichertennummer.Parse("A123456780");
        Assert.Equal("A123456780", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("A123456780", DeutschlandKrankenversichertennummer.Compact("A123456780"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["A123456780", "\u00a7123456780", ""];
        var accepted = inputs.Where(DeutschlandKrankenversichertennummer.IsValid).ToArray();
        Assert.Equal(new[] { "A123456780" }, accepted);

        var problems = inputs.Select(DeutschlandKrankenversichertennummer.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<DeutschlandKrankenversichertennummerException>(() => DeutschlandKrankenversichertennummer.Parse("\u00a7123456780"));
        Assert.Equal(DeutschlandKrankenversichertennummerError.Characters, thrown.Error);
        Assert.False(DeutschlandKrankenversichertennummer.TryParse("\u00a7123456780", out _));
    }
}
