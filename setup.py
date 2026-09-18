from setuptools import Extension, setup
from Cython.Build import cythonize
from sys import argv, platform
from os import cpu_count, environ
from subprocess import SubprocessError, run


IS_WINDOWS = platform in ("cygwin", "win32")


def get_compile_args():

    if IS_WINDOWS:
        if USE_MINGW:
            return mingw_compile_args

        return msvc_compile_args

    return linux_compile_args


def get_link_args():

    if IS_WINDOWS:
        if USE_MINGW:
            return mingw_link_args

        return msvc_link_args

    return linux_link_args


def is_mingw():
    if not IS_WINDOWS:
        return False

    if any(arg in argv for arg in ("--compiler=mingw32", "mingw32")):
        return True

    if environ.get("DISTUTILS_USE_SDK", "").lower() == "mingw":
        return True

    try:
        result = run(
            ["gcc", "--version"],  # noqa: S607
            capture_output=True,
            text=True,
            timeout=1,
        )
        if any(
            compiler in result.stdout.lower()
            for compiler in ("gcc", "mingw")
        ):
            return True
    except SubprocessError:
        pass

    return False


USE_MINGW = is_mingw()
linux_compile_args = [
    "-O3",
    "-march=native",
    "-mtune=native",
    "-funroll-loops",
    "-fomit-frame-pointer",
    "-fno-stack-protector",
    "-ffast-math",
    "-fno-math-errno",
    "-fno-trapping-math",
    "-fno-semantic-interposition",
    "-fvisibility=hidden",
    "-flto=auto",
]
linux_link_args = [
    "-O3",
    "-flto=auto",
    "-fuse-linker-plugin",
]
mingw_compile_args = [
    "-O3",
    "-march=native",
    "-mtune=native",
    "-funroll-loops",
    "-fomit-frame-pointer",
    "-fno-stack-protector",
    "-ffast-math",
    "-fno-math-errno",
    "-fno-trapping-math",
    "-fno-semantic-interposition",
    "-fvisibility=hidden",
    "-flto=auto",
    "-DMS_WIN64",
    "-mfpmath=sse",
    "-msse4.2",
    "-fno-asynchronous-unwind-tables",
    "-fno-unwind-tables",
    "-fno-exceptions",
    "-fno-ident",
    "-fmerge-all-constants",
    "-fno-keep-inline-dllexport",
]
mingw_link_args = [
    "-O3",
    "-flto=auto",
    "-fuse-linker-plugin",
    "-static-libgcc",
    "-static-libstdc++",
    "-Wl,-O1",
    "-Wl,--strip-all",
    "-Wl,--gc-sections",
    "-Wl,--as-needed",
    "-Wl,--no-undefined",
    "-shared",
    "-s",
    "-Wl,--enable-auto-import",
    "-Wl,--enable-runtime-pseudo-reloc",
    "-Wl,--disable-auto-image-base",
    "-Wl,--dynamicbase",
    "-Wl,--nxcompat",
]
msvc_compile_args = [
    "/O2",
    "/GS-",
    "/arch:AVX2",
    "/fp:fast",
    "/GL",
    "/Gw",
    "/Gy",
    "/Oi",
    "/Ot",
    "/Ob2",
]
msvc_link_args = [
    "/LTCG",
    "/OPT:REF",
    "/OPT:ICF",
]
cython_directives = {
    "language_level": "3",
    "boundscheck": False,
    "wraparound": False,
    "initializedcheck": False,
    "nonecheck": False,
    "embedsignature": False,
    "profile": False,
    "linetrace": False,
    "binding": False,
    "cdivision": True,
    "overflowcheck": False,
    "overflowcheck.fold": False,
}
extensions = [
    Extension(
        "elephant_hunter.clickhouse",
        ["src/elephant_hunter/clickhouse.pyx"],
        extra_compile_args=get_compile_args(),
        extra_link_args=get_link_args(),
    ),
    Extension(
        "elephant_hunter.convertor",
        ["src/elephant_hunter/convertor.pyx"],
        extra_compile_args=get_compile_args(),
        extra_link_args=get_link_args(),
    ),
]


for module in [
    "arrowlib.builder",
    "arrowlib.codecs",
    "arrowlib.flags",
    "arrowlib.table",
    "compress.zstd",
    "extractor",
    "mallocbuffer",
    "mapping",
    "message",
    "nested",
    "reader",
    "record_batch",
    "schema",
    "utils",
]:
    ext = Extension(
        f"elephant_hunter.core.{module}",
        [f"src/elephant_hunter/core/{module}".replace(".", "/") + ".pyx"],
        extra_compile_args=get_compile_args(),
        extra_link_args=get_link_args(),
    )
    extensions.append(ext)

for module in [
    "io",
    "arrays",
    "bools",
    "bytes",
    "dates",
    "floats",
    "geometry",
    "integers",
    "intervals",
    "networks",
    "numerics",
    "times",
    "timestamps",
    "uuids",
    "vectors",
]:
    ext = Extension(
        f"elephant_hunter.core.pgcodecs.{module}",
        [
            f"src/elephant_hunter/core/pgcodecs/{module}"
            .replace(".", "/") + ".pyx"
        ],
        extra_compile_args=get_compile_args(),
        extra_link_args=get_link_args(),
    )
    extensions.append(ext)


setup(
    name="elephant-hunter",
    version="0.2.7",
    package_dir={"": "src"},
    packages=[
        "elephant_hunter",
        "elephant_hunter.core",
        "elephant_hunter.core.arrowlib",
        "elephant_hunter.core.compress",
        "elephant_hunter.core.pgcodecs",
    ],
    package_data={
        "elephant_hunter": [
            "core/*.pxd",
            "core/arrowlib/*.pxd",
            "core/compress/*.pxd",
            "core/pgcodecs/*.pxd",
        ]
    },
    ext_modules=cythonize(
        extensions,
        include_path=["src"],
        compiler_directives=cython_directives,
        annotate=False,
        nthreads=cpu_count() if not IS_WINDOWS else None,
    ),
    include_package_data=True,
    setup_requires=["Cython>=3.0.10"],
    zip_safe=False,
    python_requires=">=3.10",
)
