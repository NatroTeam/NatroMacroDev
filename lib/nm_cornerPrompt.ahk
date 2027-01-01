nm_cornerPrompt() {
	global OCREngine
	GetRobloxClientPos()
	pBMScreen := Gdip_BitmapFromScreen(windowX + (windowWidth - 400) "|" windowY + windowHeight * 2 // 3  "|400|" windowHeight // 3)
	lines := []
	try lines := OCREngine.ReadFromGpBitmap(pBMScreen).Lines
	Gdip_DisposeImage(pBMScreen)
	return lines
}
