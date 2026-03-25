; Rebuilds the current surface from the active coefficients.
pro zernike_calc, event
	widget_control, event.top, get_uvalue=data, /no_copy

	*data.Z = fltarr(data.img_size, data.img_size)
	for ind=0,data.n_z-1 do *data.Z += (*data.Z_nm)[ind,*,*] * (*data.c)[ind]

	widget_control, event.top, set_uvalue=data, /no_copy
end
