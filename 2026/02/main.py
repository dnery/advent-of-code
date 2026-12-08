from io import TextIOWrapper
from pathlib import Path

THING = "roygbv"


def main(program: TextIOWrapper) -> None:
    i = 0
    t = 0
    while True:
        ch = program.read(1)
        if not ch or not ch.isalpha():
            break
        d = 0
        while ch != THING[i] or d == 0:
            i = (i + 1) % len(THING)
            d += 1
        t += d
    print(t)


if __name__ == "__main__":
    cd = Path(__file__).resolve().parent
    with open(Path(cd, "input"), "r", encoding="utf-8") as fp:
        main(fp)
