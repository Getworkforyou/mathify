# Build Instructions for Mathify (Swift Version)

## Prerequisites

### macOS
Swift comes pre-installed with Xcode. To install Xcode:
```bash
xcode-select --install
```

### Linux (Ubuntu/Debian)
```bash
# Install dependencies
sudo apt-get update
sudo apt-get install \
  binutils \
  git \
  gnupg2 \
  libc6-dev \
  libcurl4-openssl-dev \
  libedit2 \
  libgcc-9-dev \
  libpython3.8 \
  libsqlite3-0 \
  libstdc++-9-dev \
  libxml2-dev \
  libz3-dev \
  pkg-config \
  tzdata \
  unzip \
  zlib1g-dev

# Download Swift (adjust version as needed)
wget https://download.swift.org/swift-5.9.2-release/ubuntu2204/swift-5.9.2-RELEASE/swift-5.9.2-RELEASE-ubuntu22.04.tar.gz

# Extract
tar xzf swift-5.9.2-RELEASE-ubuntu22.04.tar.gz

# Add to PATH
export PATH=/path/to/swift-5.9.2-RELEASE-ubuntu22.04/usr/bin:$PATH

# Verify installation
swift --version
```

### Linux (CentOS/RHEL/Fedora)
```bash
# Install dependencies
sudo yum install \
  binutils \
  gcc \
  git \
  glibc-static \
  libbsd-devel \
  libedit-devel \
  libicu-devel \
  libstdc++-static \
  pkg-config \
  python3 \
  sqlite

# Download and install Swift (similar to Ubuntu instructions)
```

## Building

### Debug Build
```bash
swift build
```

The executable will be located at:
```
.build/debug/mathify
```

### Release Build (Optimized)
```bash
swift build -c release
```

The executable will be located at:
```
.build/release/mathify
```

### Running Without Installing
```bash
# Debug
swift run mathify --help

# Release
.build/release/mathify --help
```

## Installing

### System-wide Installation (macOS/Linux)
```bash
# Build in release mode
swift build -c release

# Copy to a directory in your PATH
sudo cp .build/release/mathify /usr/local/bin/

# Verify installation
mathify --version
```

### User Installation (no sudo required)
```bash
# Build in release mode
swift build -c release

# Copy to user local bin
mkdir -p ~/.local/bin
cp .build/release/mathify ~/.local/bin/

# Add to PATH if not already (add to ~/.bashrc or ~/.zshrc)
export PATH="$HOME/.local/bin:$PATH"

# Verify installation
mathify --version
```

## Testing

### Run All Tests
```bash
swift test
```

### Run Specific Test
```bash
swift test --filter MathifyTests.testXMLEscaping
```

### Run with Verbose Output
```bash
swift test --verbose
```

## Development

### Using Xcode
```bash
# Generate Xcode project
swift package generate-xcodeproj

# Open in Xcode
open Mathify.xcodeproj
```

### Using VS Code
1. Install the Swift extension for VS Code
2. Open the project folder
3. The extension will automatically detect the Swift package

## Troubleshooting

### "swift: command not found"
Swift is not installed or not in your PATH. See Prerequisites section.

### "error: no such module 'ArgumentParser'"
Dependencies haven't been fetched. Run:
```bash
swift package resolve
```

### Linker errors on Linux
Make sure all development libraries are installed:
```bash
sudo apt-get install libxml2-dev libcurl4-openssl-dev
```

### Slow build times
Use release mode for production:
```bash
swift build -c release
```

## Distribution

### Creating a Binary Package

#### macOS
```bash
# Build for your architecture
swift build -c release

# Create a distributable package
mkdir -p mathify-macos/bin
cp .build/release/mathify mathify-macos/bin/
cp README.md mathify-macos/
cp LICENSE mathify-macos/

# Create archive
tar czf mathify-macos.tar.gz mathify-macos/
```

#### Linux
```bash
# Build static binary (if possible)
swift build -c release

# Create distributable package
mkdir -p mathify-linux/bin
cp .build/release/mathify mathify-linux/bin/
cp README.md mathify-linux/
cp LICENSE mathify-linux/

# Create archive
tar czf mathify-linux.tar.gz mathify-linux/
```

## Clean Build

To clean all build artifacts:
```bash
swift package clean
```

To completely reset (removes all dependencies too):
```bash
rm -rf .build
swift package resolve
```

## CI/CD Integration

### GitHub Actions Example
```yaml
name: Build

on: [push, pull_request]

jobs:
  build:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v2
      - name: Build
        run: swift build -c release
      - name: Test
        run: swift test
```

### Docker Build
```dockerfile
FROM swift:5.9

WORKDIR /app
COPY . .

RUN swift build -c release

CMD [".build/release/mathify", "--help"]
```

Build and run:
```bash
docker build -t mathify .
docker run mathify
```

## Performance Tips

1. **Always use release mode for production:**
   ```bash
   swift build -c release
   ```

2. **Optimize batch size for your files:**
   ```bash
   mathify -i large.xhtml -o output.xhtml --batch-size 5000
   ```

3. **Use multiple cores (Swift automatically parallelizes where possible)**

4. **For very large files, consider splitting them first**

## Support

For build issues:
1. Check Swift version: `swift --version`
2. Verify dependencies: `swift package resolve`
3. Clean build: `swift package clean && swift build`
4. Check logs for specific errors

For more help, open an issue on GitHub with:
- Swift version
- Operating system
- Full error message
- Build command used
