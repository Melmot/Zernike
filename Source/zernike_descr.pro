; Returns a readable aberration name for a Zernike mode.
function zernike_descr, n, m
	roman_num = ['prim', 'second', 'terti', 'quatern', 'quin', 'sen', 'septen', $
				'octon', 'non', 'den', 'unden', 'duoden', 'treden', 'quattuorden', $
				'quinden', 'seden', 'septendecen', 'octodecen', 'novemdecen', 'vicen']
	greek_num = ['mono', 'di', 'tre', 'quadra', 'penta', 'hexa', 'hepta', 'octo', $
				'ennea', 'deca', 'hendeca', 'dodeca', 'decatria', 'decatessara', $
				'decapenta', 'decahexa', 'decahepta', 'decaocto', 'decaennea', 'icosi']

	if m gt 0 then if m mod 2 eq 0 then descr = 'vertical ' $
					   else if m eq 1 then descr = 'horizontal ' $
							  else descr = 'oblique '
	if m lt 0 then if m mod 2 eq 0 then descr = 'oblique ' $
					   else descr = 'vertical '

	mod_m = abs(m)
	if mod_m gt 2 then begin
		if mod_m le n_elements(greek_num) then greek_root = greek_num[mod_m-1] $
			else greek_root = string(mod_m, format='(i0)')
	endif

	case mod_m of
	0: begin
		case n of
		0: descr = 'piston'
		2: descr = 'defocus'
		4: descr = 'spherical'
		else: descr = roman_num[(n-4)/2] + 'ary spherical'
		endcase
	end
	1: begin
		case n of
		1: descr += 'tilt'
		3: descr += 'coma'
		else: descr += roman_num[(n-3)/2] + 'ary coma'
		endcase
	end
	2: begin
		if n eq 2 then descr += 'astigmatism' $
			  else descr += roman_num[(n-2)/2] + 'ary astigmatism'
	end
	else: if n eq mod_m then descr += greek_root + 'foil' $
			else descr += roman_num[(n-mod_m)/2] + 'ary ' + greek_root + 'foil'
	endcase

	descr = strupcase(strmid(descr, 0, 1)) + strmid(descr, 1)
	return, descr
end
