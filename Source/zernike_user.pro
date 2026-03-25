; Evaluates the user-supplied surface expression on the current grid.
pro zernike_user, event
	widget_control, event.top, get_uvalue=data
	widget_control, event.id, get_value=user_func
	x = *data.xx
	y = *data.yy
	r = *data.rho
	phi = *data.phi

	void = execute('surf = ' + user_func[0])
	if ~void then begin
		void = dialog_message('Unable to evaluate the user-defined surface.', /error)
		return
	endif

	zernike_fit_surface, event, surf

end
