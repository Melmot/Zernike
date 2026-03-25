; Handles manual coefficient edits and keeps fields and sliders in sync.
pro zernike_change, event, uname=uname, slider=slider, field=field, reset=reset, set=set
	widget_control, event.top, get_uvalue=data, /no_copy

	if keyword_set(slider) then begin
		ind = stregex(uname, '[0-9]+', /extract)
		(*data.c)[ind] = (event.value/100. - 1)*data.c_max
		field_widget = widget_info(event.top, find_by_uname=string(ind, format='("field_z",i0)'))
		widget_control, field_widget, set_value=string((*data.c)[ind], format='(f0.3)')
	endif

	if keyword_set(field) then begin
		ind = stregex(uname, '[0-9]+', /extract)
		widget_control, event.id, get_value=value
		(*data.c)[ind] = (float(value) < data.c_max) > (-data.c_max)
		widget_control, event.id, set_value=string((*data.c)[ind], format='(f0.3)')
		slider_widget = widget_info(event.top, find_by_uname=string(ind, format='("slider_z",i0)'))
		widget_control, slider_widget, set_value=((*data.c)[ind]/data.c_max+1)*100
	endif

	if keyword_set(reset) then begin
		*data.c = fltarr(data.max_n_z)
		set = 1
	endif

	if keyword_set(set) then begin
		for ind=0,data.n_z-1 do begin
			field_widget = widget_info(event.top, find_by_uname=string(ind, format='("field_z",i0)'))
			widget_control, field_widget, set_value=string((*data.c)[ind], format='(f0.3)')
			slider_widget = widget_info(event.top, find_by_uname=string(ind, format='("slider_z",i0)'))
			widget_control, slider_widget, set_value=((*data.c)[ind]/data.c_max+1)*100
		endfor
	endif

	widget_control, event.top, set_uvalue=data, /no_copy
	zernike_calc, event
	zernike_draw, event
end
