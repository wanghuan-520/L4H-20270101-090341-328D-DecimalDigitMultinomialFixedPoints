from itertools import product
from math import factorial


def digit_sum(n, base):
    total = 0
    while n:
        n, digit = divmod(n, base)
        total += digit
    return total


def vfact(n, p):
    total = 0
    while n:
        n //= p
        total += n
    return total


A = [vfact(d, 2) for d in range(10)]
B = [vfact(d, 5) for d in range(10)]
gap = [3*d-4*(A[d]-B[d]) for d in range(10)]
assert gap == [0, 3, 2, 5, 0, 7, 6, 9, 0, 3]
assert all(d <= 3*gap[d] for d in range(10) if d not in (4,8))
assert all(gap[d] >= 3 for d in (1,3,5,7,9))
assert 4*digit_sum(1089,2)-digit_sum(1089,5) == -1


examples = [(d,) for d in range(1,10)]
examples += list(product(range(10),repeat=4))
examples += [tuple([8]*a+[4]*b+[9]*c)
             for a in range(15) for b in range(15) for c in range(5)]
branch = 0
for ds in examples:
    s=sum(ds)
    u=vfact(s,2)-sum(A[d] for d in ds)
    v=vfact(s,5)-sum(B[d] for d in ds)
    if u<=v:
        branch+=1
        assert sum(gap[d] for d in ds)<=4*digit_sum(s,2)-digit_sum(s,5)
        assert sum(d for d in ds if d not in (4,8))<=12*digit_sum(s,2)-3*digit_sum(s,5)

s=639
f=factorial(s)
max_denominator = factorial(9)**(s//9)*factorial(s%9)
assert 10**1122 * max_denominator <= f
assert 10**1517 <= f < 10**1518
assert vfact(s,5)==158
assert 10**1359 <= f // 10**158
s = 648
assert factorial(s)**4 >= 10**(5*s + 4*720)
assert 649**4 >= 10**5
assert factorial(639)**9 >= 10**(9*1122) * factorial(9)**639
assert 640**9 >= factorial(9)
assert min(sum(s//2**j for j in range(4,20)),sum(s//5**j for j in range(2,20)))==31
print(f'{len(examples)} exact histogram examples; {branch} have v2<=v5. All inequalities passed.')
print('At S=639: at least 1123 digits, 879 zeros, 721 internal zeros, 31 trailing zeros.')
