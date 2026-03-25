; Fits a surface to the active basis and stores its peak amplitude separately.
pro zernike_fit_surface, event, surf
	widget_control, event.top, get_uvalue=data, /no_copy

	surf *= *data.mask
	amp = max(abs(surf))
	if amp gt 0 then fit_surf = surf/amp else fit_surf = surf
	*data.c = fltarr(data.max_n_z)

	for ind=0,data.n_z-1 do begin
		basis = (*data.Z_nm)[ind,*,*]
		basis_norm = total(basis^2)
		(*data.c)[ind] = total(fit_surf*basis)/basis_norm
	endfor
	coeff_max = max(abs((*data.c)[0:data.n_z-1]))
	if coeff_max gt 0 then (*data.c) /= coeff_max
	amp_str = strtrim(string(amp, format='(f0.3)'), 2)
	widget_control, widget_info(event.top, find_by_uname='export_amp'), set_value=amp_str

	small = where(abs((*data.c)[0:data.n_z-1]) lt 1e-3, n_small)
	if n_small gt 0 then (*data.c)[small] = 0.

	widget_control, event.top, set_uvalue=data, /no_copy

	zernike_change, event, /set
end
