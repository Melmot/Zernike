; Evaluates one Zernike basis function on the supplied polar grid.
function zernike_Znm, n, m, rho, fi, mask
	if m gt n then return, -1
	if (n-m) mod 2 then return, -1

	even = m ge 0
	m_abs = abs(m)

	k = dindgen((n-m_abs)/2+1)
	a = (-1.)^k*factorial(n-k)/factorial(k)/factorial((n+m_abs)/2 - k)/factorial((n-m_abs)/2 - k)

	R_nm = fltarr(size(rho, /dim))
	for k=0,(n-m_abs)/2 do R_nm += a[k]*rho^(n-2*k)

	if even then Z_nm = temporary(R_nm)*cos(m_abs*fi) $
			else Z_nm = temporary(R_nm)*sin(m_abs*fi)

	return, Z_nm*mask
end
