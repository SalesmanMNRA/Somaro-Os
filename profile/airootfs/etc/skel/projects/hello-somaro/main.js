#!/usr/bin/env node
// Hello SoMaro - sample Node.js program.
const red = "\x1b[38;2;225;29;46m";
const yellow = "\x1b[38;2;255;214;10m";
const white = "\x1b[38;2;245;245;242m";
const reset = "\x1b[0m";

console.log(`${red}▞▞${reset} ${white}SoMaro OS${reset} ${yellow}1.00.1 Early Access${reset}`);
console.log(`${white}Node.js ${process.version} works. Edit this file and run it again.${reset}`);
