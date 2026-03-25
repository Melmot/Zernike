# Zernike Inspector

This is a simple IDL widget for inspecting and working with optical surfaces in terms of Zernike polynomials. It is designed for quick visual exploration, manual tuning of aberration terms, and practical import and export of surfaces or coefficient sets.

![Zernike main window](Images/Screenshot.png)

### Using the program

The left panel contains the coefficient controls, and the right side shows the resulting surface together with two orthogonal cross-sections. The cross-sections follow the mouse cursor; left click fixes the current position and right click releases it again.

The number of used coefficients is controlled by the `Maximum order` and `Number of coefficients` selectors at the top of the left panel. Using more coefficients gives a more flexible surface description, but it also makes the program slower to calculate and update. The coefficients are listed in Noll order, and each of them can be adjusted either numerically in the text field or interactively with the slider.

The surface can be loaded from a text file, defined by a user expression, or generated randomly. `User function` lets you enter a surface in either Cartesian or polar coordinates. `Load surface` reads a plain text table of surface values and decomposes it into the active Zernike basis. `Load coefficients` reads a plain text row of coefficients. `Reset` resets the current state, and `Random` creates a random surface. `Save image` exports the graphics view, `Save surface` writes the current surface to a plain text table, `Save coefficients` writes the active coefficients as a tab-separated row of values, and `Print coefficients` sends the same list to the IDL console.

Please note that both the displayed coefficients and the surface are normalized for convenient interactive work. The `Amplitude` field sets the scale of the corresponding real surface, and this is taken into account during import and export.

### Running

The code is provided as an IDL project with editable source files. The program was written and tested in IDL 6.4, but should most likely also work in newer versions.

To run the program, first compile the project source files. You can then either run the main `zernike` procedure or simply run the project itself.

### Project contents

- [`Images/`](Images) contains the required graphics.
- [`Sample data/`](Sample%20data) contains example surface and coefficient files for testing the import functionality.
- [`Source/`](Source) contains all the necessary IDL code.
- [`prefs.ini`](prefs.ini) stores user-editable startup and layout settings.
- [`Zernike.prj`](Zernike.prj) is the main project file.
