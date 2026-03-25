; Loads a rectangular-grid surface and resamples it to the internal grid.
pro zernike_import, event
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
	n_rows = 0L
	n_cols = 0L
	format_msg = 'Expected format: a rectangular text table with at least 2 rows and 2 columns, numeric values separated by spaces, optional # comments.'

	catch, error_status
	if error_status ne 0 then begin
		if txt_file ge 0 then free_lun, txt_file
		catch, /cancel
		void = dialog_message('Unable to read the selected file as a surface. ' + format_msg, /error)
		return
	endif

	openr, txt_file, imp_path, /get_lun
	while ~eof(txt_file) do begin
		readf, txt_file, line, format='(A)'
		com_pos = strpos(line, '#')
		if com_pos ne -1 then line = strmid(line, 0, com_pos)
		line = strtrim(line, 2)
		if line eq '' then continue

		tokens = strsplit(line, ' ', /extract)
		curr_cols = n_elements(tokens)
		if curr_cols lt 2 then begin
			free_lun, txt_file
			txt_file = -1L
			catch, /cancel
			void = dialog_message('Each surface row must contain at least two numeric values. ' + format_msg, /error)
			return
		endif

		values = float(tokens)
		if total(finite(values)) ne curr_cols then begin
			free_lun, txt_file
			txt_file = -1L
			catch, /cancel
			void = dialog_message('Surface file must contain only finite numeric values. ' + format_msg, /error)
			return
		endif

		if n_rows eq 0 then n_cols = curr_cols
		if (n_rows gt 0) and (curr_cols ne n_cols) then begin
			free_lun, txt_file
			txt_file = -1L
			catch, /cancel
			void = dialog_message('Surface file must contain a rectangular numeric table. ' + format_msg, /error)
			return
		endif

		n_rows += 1L
	endwhile
	free_lun, txt_file
	txt_file = -1L

	if n_rows eq 1 then begin
		catch, /cancel
		void = dialog_message('Selected file looks like a coefficient list. Use Load coefficients for coefficient files.', /error)
		return
	endif
	if (n_rows lt 2) or (n_cols lt 2) then begin
		catch, /cancel
		void = dialog_message('Surface file must contain at least two rows and two columns. ' + format_msg, /error)
		return
	endif

	ascii_data = read_ascii(imp_path, delimiter=' ', comment_symbol='#')
	surface = float(ascii_data.(0))
	catch, /cancel

	n_dims = size(surface, /n_dimensions)
	if n_dims eq 1 then begin
		void = dialog_message('Selected file looks like a coefficient list. Use Load coefficients for coefficient files.', /error)
		return
	endif
	if n_dims ne 2 then begin
		void = dialog_message('Surface file must contain a 2D numeric table. ' + format_msg, /error)
		return
	endif

	surface_dims = size(surface, /dim)
	if (surface_dims[0] lt 2) or (surface_dims[1] lt 2) then begin
		void = dialog_message('Surface file must contain at least two rows and two columns. ' + format_msg, /error)
		return
	endif
	if total(finite(surface)) ne n_elements(surface) then begin
		void = dialog_message('Surface file must contain only finite numeric values. ' + format_msg, /error)
		return
	endif

	fit_surf = congrid(surface, data.img_size, data.img_size, /interp)
	zernike_fit_surface, event, fit_surf
end
