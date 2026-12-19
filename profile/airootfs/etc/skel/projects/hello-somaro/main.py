#!/usr/bin/env python3
"""Hello SoMaro - sample Python program."""

RED = "\033[38;2;225;29;46m"
YELLOW = "\033[38;2;255;214;10m"
WHITE = "\033[38;2;245;245;242m"
RESET = "\033[0m"


def main() -> None:
    print(f"{RED}▞▞{RESET} {WHITE}SoMaro OS{RESET} {YELLOW}1.00.1 Early Access{RESET}")
    print(f"{WHITE}Python works. Edit this file and run it again.{RESET}")


if __name__ == "__main__":
    main()
