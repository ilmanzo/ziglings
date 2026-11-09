//
// In the previous exercise, we called standard c functions.
// How about we write our own c library now?
//
// Not only can we call external functions from Zig, we can also
// provide ("export") functions in Zig that can be called from the outside!
//

const print = @import("std").debug.print;

// This struct conforms to the c abi!
// No funny business from the Zig compiler here, please.
const Pair = extern struct { a: c_int, b: c_int };

// This function is exported to be accessible to the outside world!
// The callconv keyword tells Zig that we would like to use c's
// calling convention.
// Therefore, we will be able to call it from c without worry.
// Note that the return type is "c_int", which represents "int" in c.
export fn just_sub(pair: Pair) callconv(.c) c_int {
    return pair.a - pair.b;
}

// adds pair.a + pair.b, then subtracts from the result "third".
// for the subtraction, it will call our "just_sub".
// take a look at ./c/097_utils.c !
// The name in the string is supposed to refer to the name of the library
// where the function is defined.
// `extern "c"` would point to "libc.so".
// `extern "097_utils"` points to lib097_utils.a (or .so for dynamic libraries).
extern "097_utils" fn add_then_sub(pair: Pair, third: c_int) c_int;

pub fn main() !void {
    const a = 50;
    const b = 13;
    const c = 21;

    // We want to call our c-defined function here!
    const result = add_then_sub(.{ .a = a, .b = b }, c);

    print("{} + {} - {} = {}\n", .{ a, b, c, result });
}

//
// Elrond will compile and link this library for you.
// However, you can try it yourself!
//
// This command compiles our c file. Zig is able to compile a bunch
// of different files by using the llvm backend (.c, .cpp, etc)
//
//    zig build-lib exercises/c/097_utils.c
//
// The result will be in your current working directory:
//
//    ls lib097_utils.a    -- linux
//    ls 097_utils.lib     -- windows
//
// Then, you can run your zig program, but be sure to tell the compiler
// about your newly compiler library. As before, we have to also link
// against the c standard library, since we could have been using it
// in our .c file.
//
//    zig run -lc exercises/097_c_interop.zig ./lib097_utils.a  -- linux
//    zig run -lc exercises/097_c_interop.zig ./097_utils.lib   -- windows
//
// In practice, you'd use zig's extensive build system, but that is
// outside the scope of this lesson!
//