#!/bin/bash
set -e

# Step 1: Go to the templately directory
cd "$(dirname "$0")"

# Step 2: Create the initial zip (versioned) in parent directory
wp dist-archive .

# Step 3: Go to parent directory
cd ..

# Step 4: Find the generated zip file (templately.*.zip) in parent directory
zipfile=$(ls templately.*.zip | head -n 1)

# Step 5: Unzip to temp directory
tmpdir="temp-zip-$$"
unzip -q "$zipfile" -d "$tmpdir"

# Step 6: Copy react-src into the correct place
cp -R templately/react-src "$tmpdir"/templately/

# Step 7: Ensure all .js.map files are present in assets/js
rsync -av --include='*.js.map' --include='*/' --exclude='*' templately/assets/js/ "$tmpdir"/templately/assets/js/

# Step 8: Re-zip everything from tempdir, output to parent with the same name
cd "$tmpdir"
zip -qr ../"$zipfile" .
cd ..

# Step 9: Clean up
rm -rf "$tmpdir"

# Optional: Remove the versioned zip from templately/
rm -f templately/$zipfile

echo "test-zip complete: $zipfile (in parent) contains react-src and .js.map files inside templately/"