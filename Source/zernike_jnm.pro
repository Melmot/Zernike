; Converts between Noll indices and (n, m) pairs.
pro zernike_jnm, j, n, m, j_to_nm=j_to_nm, nm_to_j=nm_to_j
	if keyword_set(j_to_nm) then begin
		n = ceil(sqrt(2*j+0.25)-1.5)
		s = j + n - (n+1)*(n+2)/2		; auxiliary value - number in the group of equal n-s
		m = ( ceil( (s+(n mod 2))/2. )*2 - (n mod 2) )*fix((-1)^j)
	endif
	if keyword_set(nm_to_j) then begin
		q = n*(n+1)/2 + abs(m)			; auxiliary value - j is either q or q+1 -
		j = q + (m eq 0) + ((q+(m gt 0)+1) mod 2)*(m ne 0)
	endif
end
