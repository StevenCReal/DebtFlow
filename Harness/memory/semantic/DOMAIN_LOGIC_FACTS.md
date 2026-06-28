# Domain Logic Facts

Repayment strategies: avalanche prioritizes highest APR, snowball prioritizes lowest balance, custom priority uses lowest priority number with APR fallback. Monthly interest is balance * apr / 12 / 100. Simulation must terminate by 600 months.
