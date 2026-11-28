# Install the Cashdesk generator

[Polski](../pl/installation.md)

Use [Docker](docker.md) to run the generator and all supported slicers in one container. For a host installation, use the steps below.

1. Install Python 3.9 or newer and OpenSCAD 2021.01 or newer. Check that `python3 --version` and `openscad --version` run from the account that will start the generator. The server uses the Python standard library.
2. Make sure that account can write to the checkout’s `build/` directory. A 3MF export also needs space in the system temporary directory.
3. From the repository root, run `python3 src/generator.py` and open [http://127.0.0.1:8765](http://127.0.0.1:8765) in a browser with JavaScript enabled. Press Ctrl+C in the terminal to stop the server.

If OpenSCAD is installed outside your PATH, specify its executable when starting the server:

```sh
OPENSCAD="/path/to/openscad" python3 src/generator.py
```

## Change the address

For a busy port, run `python3 src/generator.py --port 8766` and use port 8766 in your browser. To use the generator from another device on your LAN, bind to the host’s LAN address and use that same address in the client’s browser. For example:

```sh
python3 src/generator.py --host 192.168.1.20
```

With that example address, open `http://192.168.1.20:8765` on the client.

Continue with the [quick start](quick-start.md). For printer-specific 3MF files, see [slicer setup](slicers.md).
