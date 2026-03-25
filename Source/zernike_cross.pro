; Updates the selected cross-section from mouse motion inside the image.
pro zernike_cross, event
	widget_control, event.top, get_uvalue=data, /no_copy

	if event.press eq 4b then data.cross_fix = 0b

	if event.press eq 1b or data.cross_fix eq 0b then begin
		if (event.x ge data.img_coord) and (event.x le data.img_edge) and (event.y ge data.img_coord) and (event.y le data.img_edge) then begin
			data.cross_x = event.x - data.img_coord
			data.cross_y = event.y - data.img_coord
			cross_changed = 1b
		endif else begin
			if data.cross_x ne -1 then cross_changed = 1b
			data.cross_x = -1
			data.cross_y = -1
		endelse
	endif

	if event.press eq 1b then begin
		data.cross_fix = 1b
		cross_changed = 1b
	endif

	cross_fix = data.cross_fix
	widget_control, event.top, set_uvalue=data, /no_copy
	if keyword_set(cross_changed) then zernike_draw, event
end
