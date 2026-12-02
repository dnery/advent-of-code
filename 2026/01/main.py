from collections import defaultdict
from collections.abc import Callable
from functools import reduce
from pathlib import Path


def _max(a: tuple[int, int], b: tuple[int, int]) -> tuple[int, int]:
    return a if a[1] > b[1] else b


def _min(a: tuple[int, int], b: tuple[int, int]) -> tuple[int, int]:
    return a if a[1] < b[1] else b


type OrderingFun = Callable[[tuple[int, int], tuple[int, int]], tuple[int, int]]


def main(nums: list[int], topn: int, fun: OrderingFun) -> None:
    fs = defaultdict(int)
    for num in nums:
        fs[num] += 1
    rv = 1
    while topn > 0:
        kv = reduce(fun, fs.items())
        del fs[kv[0]]
        rv *= kv[0]
        topn -= 1
    print(rv)


if __name__ == "__main__":
    cd = Path(__file__).resolve().parent
    with open(Path(cd, "input"), "r") as fp:
        nums = [int(it) for it in fp]
        # part 1
        main(nums, 3, _max)
        # part 2
        main(nums, 3, _min)
