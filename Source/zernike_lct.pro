; Builds the colortable used for surface display.
pro zernike_lct, first=first, last=last, r=r, g=g, b=b, set=set
	if ~keyword_set(first) then first = 240
	if ~keyword_set(last) then last = 0
	device, dec=0
	loadct, 33, /silent
	tvlct, r, g, b, /get
	r[0] = first
	g[0] = first
	b[0] = first
	r[255] = last
	g[255] = last
	b[255] = last
	if keyword_set(set) then tvlct, r, g, b

end
