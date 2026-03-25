; Redraws the surface image and both normalized cross-sections.
pro zernike_draw, event
	widget_control, event.top, get_uvalue=data, /no_copy

	surface_peak = max(abs(*data.Z))
	display_scale = surface_peak > 1
	mask1 = (*data.rho gt 1) and (*data.rho lt 1.1)
	tvimg = bytscl(*data.Z - 2*display_scale*(1- *data.mask) + 2*display_scale*mask1, min=-1.008*display_scale, max=1.008*display_scale)

	device, get_dec=old_dec
	tvlct, old_r, old_g, old_b, /get
	device, dec=0
	tvlct, data.lct[0,*], data.lct[1,*], data.lct[2,*]

	set_plot, 'z'
	device, set_resolution=[data.view_size, data.view_size]

	plot, [-1,1], [0,0], xr=[-1,1], yr=[-1,1], xst=1, yst=1, pos=data.pos_x, chars=0.8, $
		font=0, xticklen=data.tick_x, yticklen=data.tick_y, yminor=2, lin=data.cross_y ge 0
	if data.cross_y ge 0 then oplot, *data.x, (*data.Z)[*, data.cross_y]/display_scale
	if data.cross_x ge 0 then oplot, [data.cross_x,data.cross_x]*2./data.img_size-1, [-1,1], lin=1

	plot, [0,0], [-1,1], xr=[-1,1], yr=[-1,1], xst=1, yst=1, /noerase, pos=data.pos_y, chars=0.8, $
		font=0, xticklen=data.tick_y, yticklen=data.tick_x, xminor=2, lin=data.cross_x ge 0
	if data.cross_x ge 0 then oplot, (*data.Z)[data.cross_x, *]/display_scale, *data.x
	if data.cross_y ge 0 then oplot, [-1,1], [data.cross_y,data.cross_y]*2./data.img_size-1, lin=1

	tv, tvimg, data.img_coord, data.img_coord

	if data.cross_x ge 0 then begin
		x1 = min(where((*data.mask)[*, data.cross_y]), max=x2)
		y1 = min(where((*data.mask)[*, data.cross_x]), max=y2)
		plot, [data.cross_x,data.cross_x], [y1,y2], lin=1, xr=[0,data.img_size-1], yr=[0,data.img_size-1], xst=5, yst=5, /noerase, pos=data.pos_img
		oplot, [x1,x2], [data.cross_y,data.cross_y], lin=1
	endif

	view = tvrd(true=3)
	set_plot, 'win'

	widget_control, widget_info(event.top, find_by_uname='view'), get_value=win_id
	wset, win_id
	tv, view

	device, dec=old_dec
	tvlct, old_r, old_g, old_b

	widget_control, event.top, set_uvalue=data, /no_copy
end

