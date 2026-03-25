; Loads coefficients from a text file and reconstructs their peak surface amplitude.
pro zernike_import_coeffs, event
	widget_control, event.top, get_uvalue=data

	default_path = data.import_path
	if default_path eq '' then default_path = data.data_dir

	imp_path = dialog_pickfile(default_extension='txt', filter='*.txt', path=default_path, dialog_parent=event.top)
	if imp_path eq '' then return

	data.import_path = file_dirname(imp_path)
	widget_control, event.top, set_uvalue=data
	if strlowcase(data.import_path) ne strlowcase(data.data_dir) then zernike_write_pref, 'import_path', data.import_path

	txt_file = -1L
	line = ''
	n_coeffs = 0L
	n_data_lines = 0L
	first_cols = 0L
	format_msg = 'Expected format: a single text row of numeric coefficient values separated by spaces or tabs, with optional # comments.'

	catch, error_status
	if error_status ne 0 then begin
		if txt_file ge 0 then free_lun, txt_file
		catch, /cancel
		void = dialog_message('Unable to read the selected file as coefficients. ' + format_msg, /error)
		return
	endif

	openr, txt_file, imp_path, /get_lun
	while ~eof(txt_file) do begin
		readf, txt_file, line, format='(A)'
		com_pos = strpos(line, '#')
		if com_pos ne -1 then line = strmid(line, 0, com_pos)
		line = strtrim(line, 2)
		if line eq '' then continue

		tokens = strsplit(line, string(9b)+' ', /extract)
		if n_elements(tokens) eq 0 then continue
		new_coeffs = float(tokens)

		if total(finite(new_coeffs)) ne n_elements(new_coeffs) then begin
			free_lun, txt_file
			txt_file = -1L
			catch, /cancel
			void = dialog_message('Coefficient file must contain only finite numeric values. ' + format_msg, /error)
			return
		endif

		curr_cols = n_elements(new_coeffs)
		if n_data_lines eq 0 then first_cols = curr_cols

		n_data_lines += 1
		if n_data_lines gt 1 then begin
			free_lun, txt_file
			txt_file = -1L
			catch, /cancel
			if (first_cols ge 2) and (curr_cols eq first_cols) then begin
				void = dialog_message('Selected file looks like a 2D surface table. Use Load surface for surface files.', /error)
			endif
			if ~((first_cols ge 2) and (curr_cols eq first_cols)) then begin
				void = dialog_message('Coefficient file must contain a single numeric row. ' + format_msg, /error)
			endif
			return
		endif

		if n_coeffs eq 0 then coeffs = new_coeffs else coeffs = [coeffs, new_coeffs]
		n_coeffs += n_elements(new_coeffs)
	endwhile
	free_lun, txt_file
	txt_file = -1L
	catch, /cancel

	if n_coeffs eq 0 then begin
		void = dialog_message('Coefficient file does not contain any values. ' + format_msg, /error)
		return
	endif

	full_coeffs = fltarr(data.max_n_z)
	n_copy = n_coeffs
	if n_copy gt data.n_z then n_copy = data.n_z
	; Longer files are truncated; shorter ones stay zero-padded.
	full_coeffs[0:n_copy-1] = coeffs[0:n_copy-1]

	surf = fltarr(data.img_size, data.img_size)
	for ind=0,data.n_z-1 do surf += (*data.Z_nm)[ind,*,*] * full_coeffs[ind]
	amp = max(abs(surf))
	amp_str = strtrim(string(amp, format='(f0.3)'), 2)
	widget_control, widget_info(event.top, find_by_uname='export_amp'), set_value=amp_str

	*data.c = fltarr(data.max_n_z)
	coeff_max = max(abs(full_coeffs[0:data.n_z-1]))
	if coeff_max gt 0 then *data.c = full_coeffs * data.c_max/coeff_max
	widget_control, event.top, set_uvalue=data

	zernike_change, event, /set
end
