; Shows or hides prebuilt coefficient rows when the active order changes.
pro zernike_set_jmax, event
	widget_control, event.top, get_uvalue=data
	uname = widget_info(event.id, /uname)
	widget_control, event.id, get_value=list
	if uname eq 'coeffs_num' then begin
		new_order = event.index
		new_n_z = fix(list[new_order])
		other_list = widget_info(event.top, find_by_uname='order_num')
	endif else begin
		new_order = fix(list[event.index])
		new_n_z = (new_order+1)*(new_order+2)/2
		other_list = widget_info(event.top, find_by_uname='coeffs_num')
	endelse
	if other_list ne 0 then widget_control, other_list, set_droplist_select=new_order
	coeffs_panel = widget_info(event.top, find_by_uname='coeffs_panel')
	if new_n_z eq data.n_z then begin
		data.active_order = new_order
		widget_control, event.top, set_uvalue=data
		return
	endif

	if new_n_z lt data.n_z then begin
	 	widget_control, event.top, update=0
		for i=new_n_z,data.n_z-1 do begin
			coeff_line = widget_info(event.top, find_by_uname=string(i, format='("line_z",i0)'))
			widget_control, coeff_line, ysize=0, map=0
		endfor
		data.n_z = new_n_z
		data.active_order = new_order
		if new_n_z lt data.max_n_z then (*data.c)[new_n_z:data.max_n_z-1] = 0.
		visible_rows = long((data.view_size-data.coeffs_offs)/data.coeff_hgt)
		coeff_scr_wdth = data.coeff_base_wdth
		if data.n_z le visible_rows then coeff_scr_wdth += data.scroll_wdth
		widget_control, event.top, set_uvalue=data
		if coeffs_panel ne 0 then widget_control, coeffs_panel, xsize=coeff_scr_wdth
		widget_control, event.top, update=1
		if coeffs_panel ne 0 then widget_control, coeffs_panel, xsize=coeff_scr_wdth
		zernike_calc, event
		zernike_draw, event
		return
	endif

	if new_n_z gt data.n_z then begin
		widget_control, event.top, update=0
		for i=data.n_z,new_n_z-1 do begin
			coeff_line = widget_info(event.top, find_by_uname=string(i, format='("line_z",i0)'))
			widget_control, coeff_line, ysize=data.coeff_hgt, map=1
		endfor
		data.n_z = new_n_z
		data.active_order = new_order
		visible_rows = long((data.view_size-data.coeffs_offs)/data.coeff_hgt)
		coeff_scr_wdth = data.coeff_base_wdth
		if data.n_z le visible_rows then coeff_scr_wdth += data.scroll_wdth
		widget_control, event.top, set_uvalue=data
		zernike_change, event, /set
		if coeffs_panel ne 0 then widget_control, coeffs_panel, xsize=coeff_scr_wdth
		widget_control, event.top, update=1
		if coeffs_panel ne 0 then widget_control, coeffs_panel, xsize=coeff_scr_wdth
		return
	endif
end

