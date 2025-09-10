# PowerShell script to start Farmer Management System with optimized memory settings

Write-Host "Starting Farmer Management System with optimized memory settings..." -ForegroundColor Green

# Set JVM memory options to prevent OOM errors
$JAVA_OPTS = "-Xms512m -Xmx1024m -XX:+UseG1GC -XX:MaxGCPauseMillis=200 -XX:+HeapDumpOnOutOfMemoryError -XX:HeapDumpPath=./heapdump.hprof"

# Set additional JVM options for better performance
$JAVA_OPTS += " -XX:+UseStringDeduplication -XX:+UseCompressedOops -XX:+UseCompressedClassPointers"

# Set memory management options
$JAVA_OPTS += " -XX:+DisableExplicitGC"

Write-Host "JVM Options: $JAVA_OPTS" -ForegroundColor Yellow
Write-Host ""

# Require system Maven (mvn)
try {
    $mvnVersion = mvn -version 2>$null
    if ($LASTEXITCODE -ne 0) { throw "Maven not found" }
    Write-Host ($mvnVersion | Select-Object -First 1) -ForegroundColor Green
} catch {
    Write-Host "Error: Maven is not installed or not in PATH" -ForegroundColor Red
    Write-Host "Install Maven or add it to PATH, then re-run this script." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Clean and compile the project
Write-Host "Cleaning and compiling the project..." -ForegroundColor Yellow
mvn clean compile -q
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: Compilation failed" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "Compilation successful!" -ForegroundColor Green

# Start the application with optimized settings
Write-Host "Starting Spring Boot application..." -ForegroundColor Yellow
Write-Host "Application will be available at: http://ec2-13-48-25-176.eu-north-1.compute.amazonaws.com:8080" -ForegroundColor Cyan

# Pass JVM flags using JAVA_TOOL_OPTIONS to avoid Maven parsing issues
$env:JAVA_TOOL_OPTIONS = $JAVA_OPTS
mvn spring-boot:run

Read-Host "Press Enter to exit" 