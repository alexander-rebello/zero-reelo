import SwiftUI

// Your Main View
struct ContentView: View {
    let instagramURL = URL(string: "https://www.instagram.com")!
    
    var body: some View {
        ZStack {
            // --- NEW: Dark background behind the status bar (RGB 13,16,20) ---
            Color(red: 13.0/255.0, green: 16.0/255.0, blue: 20.0/255.0).ignoresSafeArea()
            
            SeamlessWebView(url: instagramURL)
            // --- NEW: Only ignore bottom safe area so the top status bar is respected ---
                .ignoresSafeArea(edges: .bottom)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
