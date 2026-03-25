; Returns the path to the project preferences file.
function zernike_prefs_path
	this = routine_info('zernike', /source)
	return, file_dirname(file_dirname(this.path), /mark_dir) + 'prefs.ini'
end

; Finds a preference name inside the parsed prefs structure.
function zernike_pref_index, prefs, pref_name
	if size(prefs, /type) ne 8 then return, -1L
	if prefs.n_pars le 0 then return, -1L
	match = where(strlowcase(prefs.pars[0:prefs.n_pars-1]) eq strlowcase(pref_name), n_match)
	if n_match gt 0 then return, match[0]
	return, -1L
end

; Reads the whole prefs.ini file into parallel name and value arrays.
function zernike_read_prefs
	com_sign = '#'
	sep_sign = '='
	prefs_path = zernike_prefs_path()
	newline = ''

	pars = strarr(1)
	vals = strarr(1)
	n_pars = 0L
	if ~file_test(prefs_path) then return, {pars:pars, vals:vals, n_pars:n_pars}

	openr, prefs_file, prefs_path, /get_lun
	while ~eof(prefs_file) do begin
		readf, prefs_file, newline, format='(A)'
		com_start = strpos(newline, com_sign)
		if com_start ne -1 then newline = strmid(newline, 0, com_start)
		sep_pos = strpos(newline, sep_sign)
		if sep_pos eq -1 then continue

		new_par = strtrim(strmid(newline, 0, sep_pos), 2)
		new_val = strtrim(strmid(newline, sep_pos+1), 2)
		if (new_par eq '') or (new_val eq '') then continue

		if n_pars eq 0 then begin
			pars[0] = new_par
			vals[0] = new_val
		endif else begin
			pars = [pars, new_par]
			vals = [vals, new_val]
		endelse
		n_pars += 1
	endwhile
	free_lun, prefs_file

	return, {pars:pars, vals:vals, n_pars:n_pars}
end

; Returns a single preference with optional numeric conversion.
function zernike_load_pref, prefs, pref_name, default, long=use_long, float=use_float
	pref_value = default
	ind = zernike_pref_index(prefs, pref_name)
	if ind ge 0 then pref_value = prefs.vals[ind]
	if keyword_set(use_long) then return, long(pref_value)
	if keyword_set(use_float) then return, float(pref_value)
	return, pref_value
end

; Updates one preference in place inside the existing prefs.ini file.
pro zernike_write_pref, pref_name, pref_value
	com_sign = '#'
	sep_sign = '='
	prefs_path = zernike_prefs_path()
	newline = ''
	updated = 0b
	n_lines = 0L
	inline_comment = ''

	if ~file_test(prefs_path) then return
	if strlowcase(pref_name) eq 'import_path' then inline_comment = '# last non-default import folder'
	if strlowcase(pref_name) eq 'export_path' then inline_comment = '# last non-default export folder'

	openr, prefs_file, prefs_path, /get_lun
	while ~eof(prefs_file) do begin
		readf, prefs_file, newline, format='(A)'
		if n_lines eq 0 then lines = newline else lines = [lines, newline]
		n_lines += 1
	endwhile
	free_lun, prefs_file

	for i=0,n_lines-1 do begin
		workline = lines[i]
		comment = ''
		com_start = strpos(workline, com_sign)
		if com_start ne -1 then begin
			comment = strtrim(strmid(workline, com_start), 2)
			workline = strmid(workline, 0, com_start)
		endif
		sep_pos = strpos(workline, sep_sign)
		if sep_pos eq -1 then continue

		line_par = strtrim(strmid(workline, 0, sep_pos), 2)
		if strlowcase(line_par) ne strlowcase(pref_name) then continue

		lines[i] = pref_name + ' = ' + pref_value
		if comment ne '' then begin
			lines[i] += '   ' + comment
		endif
		if (comment eq '') and (inline_comment ne '') then begin
			lines[i] += '   ' + inline_comment
		endif
		updated = 1b
		break
	endfor

	if ~updated then begin
		newline = pref_name + ' = ' + pref_value
		if inline_comment ne '' then newline += '   ' + inline_comment
		if n_lines gt 0 then lines = [lines, newline] else lines = newline
	endif

	openw, prefs_file, prefs_path, /get_lun
	if n_elements(lines) gt 0 then begin
		for i=0,n_elements(lines)-1 do printf, prefs_file, lines[i]
	endif
	free_lun, prefs_file
end
