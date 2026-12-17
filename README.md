# Kaprekar's Constant

### In number theory, Kaprekar's routine is an iterative algorithm named after its inventor, Indian mathematician D. R. Kaprekar. Each iteration starts with a four-digit random number, sorts the digits into descending and ascending order, and calculates the difference between the two new numbers.

As an example, starting with the number <b><u>8991</u></b> in base 10:

```
9981 – 1899 = 8082
8820 – 0288 = 8532
8532 – 2358 = 6174
7641 – 1467 = 6174

```
> <span style="color:yellow;">6174</span>, known as Kaprekar's constant, is a fixed point of this algorithm. Any four-digit number (in base 10) with at least two distinct digits will reach 6174 within seven iterations. The algorithm runs on any natural number in any given number base.
>> The algorithm will not work when all numbers are the same, e.g., **1111**, **2222**, **3333** ...**9999** since sorting and subtracting yields zeros.
