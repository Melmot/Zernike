; Fills the active coefficient set with random values in [-1, 1].
pro zernike_random, event
	widget_control, event.top, get_uvalue=data

	*data.c = fltarr(data.max_n_z)
	(*data.c)[0:data.n_z-1] = round((randomu((systime(/sec) mod 1)*1e3, data.n_z)*2-1)*1000.)/1000.

	widget_control, event.top, set_uvalue=data

	zernike_change, event, /set
end
