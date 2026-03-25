; Exports the current view, surface, or coefficient list.
pro zernike_export, event, uname
	type = strmid(uname, strpos(uname, '_')+1)
	amp_widget = widget_info(event.top, find_by_uname='export_amp')
	widget_control, amp_widget, get_value=amp_str
	amp = float(amp_str[0])
	widget_control, event.top, get_uvalue=data

	z_peak = max(abs(*data.Z))
	scale = 0.
	if z_peak gt 0 then scale = amp/z_peak

	if type eq 'print' then begin
		c_str = strjoin(string((*data.c)[0:data.n_z-1]*scale, format='(e0.6)'), string(9b))
		j_max = (*data.j)[data.n_z-1]

		print, ''
		print, 1, j_max, format='("Zernike coefficients ",i0," to ",i0,":")'
		print, c_str
		print, ''
		return
	endif

	default_path = data.export_path
	if default_path eq '' then default_path = data.data_dir
	default_extension = type
	file_filter = '*.'+type
	if type eq 'surf' then begin
		default_extension = 'txt'
		file_filter = '*.txt'
	endif

	exp_path = dialog_pickfile(default_extension=default_extension, filter=file_filter, path=default_path, /write, /overwrite, dialog_parent=event.top)
    if exp_path eq '' then return

    data.export_path = file_dirname(exp_path)
    widget_control, event.top, set_uvalue=data
    if strlowcase(data.export_path) ne strlowcase(data.data_dir) then zernike_write_pref, 'export_path', data.export_path

	if type eq 'png' then begin
		widget_control, widget_info(event.top, find_by_uname='view'), get_value=win_id
		wset, win_id
		img = tvrd(/true)
		write_png, exp_path, img
	endif

	if type eq 'txt' then begin
		c_str = strjoin(string((*data.c)[0:data.n_z-1]*scale, format='(e0.6)'), string(9b))

		openw, txt_file, exp_path, /get_lun
		printf, txt_file, '# Zernike coefficient export'
		printf, txt_file, '# Coefficients are tab-separated and follow Noll numbering.'
		printf, txt_file, '# Peak surface amplitude = ' + amp_str[0]
		printf, txt_file, c_str
		free_lun, txt_file
	endif

	if type eq 'surf' then begin
		surf = *data.Z * scale
		openw, txt_file, exp_path, /get_lun
		printf, txt_file, '# Zernike surface export'
		printf, txt_file, '# Rows correspond to y from -1 to 1.'
		printf, txt_file, '# Columns correspond to x from -1 to 1.'
		printf, txt_file, '# Peak surface amplitude = ' + amp_str[0]
		for j=0,data.img_size-1 do printf, txt_file, strjoin(string(surf[*, j], format='(e0.6)'), ' ')
		free_lun, txt_file
	endif
end
