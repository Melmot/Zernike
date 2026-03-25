; Dispatches widget events to the matching handler.
pro zernike_event, event
	uname = widget_info(event.id, /uname)
	if strmatch(uname, 'slider_z*') then zernike_change, event, uname=uname, /slider
	if strmatch(uname, 'field_z*') then zernike_change, event, uname=uname, /field
	if strmatch(uname, 'exp_*') then zernike_export, event, uname
	case uname of
		'view': zernike_cross, event
		'reset': zernike_change, event, /reset
		'import_surface': zernike_import, event
		'import_coeffs': zernike_import_coeffs, event
		'user': zernike_user, event
		'random': zernike_random, event
		'coeffs_num': zernike_set_jmax, event
		'order_num': zernike_set_jmax, event
	else: begin
	endelse
	endcase
end

; Frees pointer-based state when the widget is destroyed.
pro zernike_cleanup, mainwin
	widget_control, mainwin, get_uvalue=data, /no_copy
	if keyword_set(data) then heap_free, data, /ptr
end

; Builds the main Zernike GUI and precomputes the basis stack.
pro zernike
	prefs = zernike_read_prefs()
	data_dir = file_dirname(file_dirname((routine_info('zernike', /source)).path), /mark_dir) + 'Sample data'
	import_path = zernike_load_pref(prefs, 'import_path', data_dir)
	export_path = zernike_load_pref(prefs, 'export_path', data_dir)
	description_width = zernike_load_pref(prefs, 'description_width', 150, /long)
	slider_width = zernike_load_pref(prefs, 'slider_width', 150, /long)
	image_size = zernike_load_pref(prefs, 'image_size', 500, /long)
	cross_section_width = zernike_load_pref(prefs, 'cross_section_width', 150, /long)
	image_margin = zernike_load_pref(prefs, 'image_margin', 30, /long)
	plot_gap = zernike_load_pref(prefs, 'plot_gap', 40, /long)
	order_limit = zernike_load_pref(prefs, 'order_limit', 20, /long)
	active_order = zernike_load_pref(prefs, 'initial_order', 7, /long)
	c_max = zernike_load_pref(prefs, 'coefficient_range', 2, /float)
	letter_wdth = 35L
	field_width = 40L
	tick_len = 4L
	scroll_wdth = 17L
	coeffs_offs = 112L
	coeffs_add_wdth = 35L

	if c_max le 0 then c_max = 2.
	if order_limit lt 0 then order_limit = 0
	if active_order lt 0 then active_order = 0
	if active_order gt order_limit then active_order = order_limit
	orders = indgen(order_limit+1)
	allowed_n_z = (orders+1)*(orders+2)/2
	max_n_z = allowed_n_z[order_limit]
	n_z = allowed_n_z[active_order]
	j = indgen(max_n_z) + 1
	zernike_jnm, j, n, m, /j_to_nm
	c = fltarr(max_n_z)
	if n_z gt 2 then c[2] = 0.5
	if n_z gt 7 then c[7] = 0.5

	panel_width = description_width + slider_width + letter_wdth + field_width + coeffs_add_wdth
	view_size = image_size + cross_section_width + 2*image_margin + plot_gap
	img_coord = plot_gap + cross_section_width + image_margin
	img_edge = view_size-image_margin-1
	pos_x = float([img_coord, plot_gap, img_edge, plot_gap+cross_section_width])/view_size
	pos_y = pos_x[[1,0,3,2]]
	pos_img = float([img_coord, img_coord, img_edge, img_edge])/view_size
	tick_x = float(tick_len)/cross_section_width
	tick_y = float(tick_len)/image_size

	dx = 2./(image_size-1)
	x = dindgen(image_size)*dx-1
	xx = rebin(x, image_size, image_size)
	yy = transpose(xx)
	rho = (xx^2 + yy^2)^0.5
	phi = atan(yy, xx)
	mask = (rho le 1)
	rho <= 1.

	Z_nm = fltarr(max_n_z, image_size, image_size)
	for ind=0,max_n_z-1 do Z_nm[ind,*,*] = zernike_Znm(n[ind], m[ind], rho, phi, mask)
	Z = fltarr(image_size, image_size)
	device, get_dec=old_dec
	tvlct, old_r, old_g, old_b, /get
	zernike_lct, first=255, last=0, r=lct_r, g=lct_g, b=lct_b
	device, dec=old_dec
	tvlct, old_r, old_g, old_b
	lct = bytarr(3, 256)
	lct[0,*] = lct_r
	lct[1,*] = lct_g
	lct[2,*] = lct_b

	data = {n_z:n_z, j:ptr_new(j), n:ptr_new(n), m:ptr_new(m), c:ptr_new(c), $
			Z:ptr_new(Z, /no_copy), Z_nm:ptr_new(Z_nm, /no_copy), $
			x:ptr_new(x, /no_copy), xx:ptr_new(xx, /no_copy), yy:ptr_new(yy, /no_copy), $
			rho:ptr_new(rho, /no_copy), phi:ptr_new(phi, /no_copy), mask:ptr_new(mask, /no_copy), $
			active_order:active_order, data_dir:data_dir, import_path:import_path, export_path:export_path, $
			max_n_z:max_n_z, c_max:c_max, coeff_hgt:0L, $
			coeff_base_wdth:panel_width, scroll_wdth:scroll_wdth, coeffs_offs:coeffs_offs, $
			img_size:image_size, plot_width:cross_section_width, img_offs:image_margin, plot_offs:plot_gap, $
			view_size:view_size, img_coord:img_coord, img_edge:img_edge, $
			cross_x:-1, cross_y:-1, cross_fix:0b, lct:lct, $
			pos_x:pos_x, pos_y:pos_y, pos_img:pos_img, tick_x:tick_x, tick_y:tick_y}

	mainwin = widget_base(title='ZERNIKE', /row, space=1, bitmap='Images/Zernike.ico')
	panel = widget_base(mainwin, /column, /base_align_center, space=0, frame=0, ysize=view_size, xpad=0, ypad=0)

	droplists_row = widget_base(panel, /row, /base_align_left, frame=0, xsize=panel_width, xpad=0, ypad=0)
	droplists = widget_base(droplists_row, uname='ncoeffs_panel', /row, /base_align_left, space=4, frame=0, xpad=0, ypad=0)
	nmax_lbl = widget_label(droplists, value='Maximum order:')
	nmax_list = widget_droplist(droplists, uname='order_num', value=string(orders), xsize=55)
	jmax_gap = widget_label(droplists, value=' ', xs=8)
	jmax_lbl = widget_label(droplists, value='Number of coefficients:')
	jmax_list = widget_droplist(droplists, uname='coeffs_num', value=string(allowed_n_z), xsize=65)

	coeffs = widget_base(panel, uname='coeffs_panel', /column, /base_align_left, space=0, frame=1, xsize=panel_width, /scroll, y_scroll_size=view_size-coeffs_offs)
	for i=0,max_n_z-1 do begin
		coeff = widget_base(coeffs, uname=string(i, format='("line_z",i0)'), /row, /base_align_center, space=2, xsize=panel_width)
		descr = widget_label(coeff, value=zernike_descr(n[i], m[i]), xs=description_width)
		letter = widget_label(coeff, value=string(j[i], format='("Z",i0," = ")'), xs=letter_wdth)
		field = widget_text(coeff, uname=string(i, format='("field_z",i0)'), value=string(c[i], format='(f0.3)'), /editable, /no_newline, tab_mode=1, scr_xsize=field_width)
		slider = widget_slider(coeff, uname=string(i, format='("slider_z",i0)'), value=(c[i]/c_max+1)*100, max=200, min=0, /drag, /suppress_value, xsize=slider_width)
		if i ge n_z then widget_control, coeff, ysize=0, map=0
	endfor

	user_base = widget_base(panel, /row, /base_align_left, space=0, xpad=0, ypad=1, xsize=panel_width)
	user_label = widget_label(user_base, value='User function: z(x,y) = z(r,phi) = ')
	user_field = widget_text(user_base, uname='user', value='', /editable, /no_newline, scr_xsize=panel_width-90)

	controls = widget_base(panel, /row, /base_align_center, space=2, frame=0, xpad=0, ypad=1)
	reset = widget_button(controls, uname='reset', value='Reset')
	rand = widget_button(controls, uname='random', value='Random')
	import_btn = widget_button(controls, uname='import_surface', value='Load surface')
	import_coeffs = widget_button(controls, uname='import_coeffs', value='Load coefficients')
	exp_img = widget_button(controls, uname='exp_png', value='Save image')

	export_base = widget_base(panel, /row, /base_align_center, space=2, frame=0, xpad=0, ypad=1)
	exp_surf = widget_button(export_base, uname='exp_surf', value='Save surface')
	exp_txt = widget_button(export_base, uname='exp_txt', value='Save coefficients', sensitive=1)
	exp_print = widget_button(export_base, uname='exp_print', value='Print coefficients', sensitive=1)
	export_amp_label = widget_label(export_base, value='Amplitude:')
	export_amp = widget_text(export_base, uname='export_amp', value='1.000', /editable, /no_newline, scr_xsize=60)

	view = widget_draw(mainwin, xsize=view_size, ysize=view_size, uname='view', /motion, /button, frame=1)

	widget_control, mainwin, /realize, xoffs=-7, yoffs=0, set_uvalue=data
	widget_control, mainwin, get_uvalue=data, /no_copy
	coeffs_panel = widget_info(mainwin, find_by_uname='coeffs_panel')
	coeff_line = widget_info(mainwin, find_by_uname='line_z0')
	; The stored row height is reused when rows are hidden and shown later.
	if coeff_line ne 0 then begin
		coeff_geom = widget_info(coeff_line, /geometry)
		data.coeff_hgt = coeff_geom.ysize
		if data.coeff_hgt le 0 then data.coeff_hgt = 24L
	endif
	visible_rows = long((view_size-coeffs_offs)/data.coeff_hgt)
	coeff_scr_wdth = data.coeff_base_wdth
	if n_z le visible_rows then coeff_scr_wdth += scroll_wdth
	if coeffs_panel ne 0 then widget_control, coeffs_panel, xsize=coeff_scr_wdth
	widget_control, mainwin, set_uvalue=data
	xmanager, 'zernike', mainwin, /no_block, cleanup='zernike_cleanup'
	widget_control, jmax_list, set_droplist_select=active_order
	widget_control, nmax_list, set_droplist_select=active_order

	zernike_calc, {top:mainwin}
	zernike_draw, {top:mainwin}
end
