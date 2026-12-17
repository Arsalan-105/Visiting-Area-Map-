import SwiftUI
import MapKit

struct VisitingArea: Identifiable, Codable {
    var id = UUID()
    
    // 30 text fields
    var name = ""
    var location = ""
    var description = ""
    var city = ""
    var country = ""
    var region = ""
    
    var bestTimeToVisit = ""
    var entryFee = ""
    var openingHours = ""
    var facilities = ""
    var activities = ""
    var nearbyAttractions = ""
    
    var historicalSignificance = ""
    var averageStay = ""
    var accessibility = ""
    var transportation = ""
    var safetyLevel = ""
    var foodOptions = ""
    
    var accommodationOptions = ""
    var localGuides = ""
    var weather = ""
    var floraFauna = ""
    var language = ""
    var culture = ""
    
    var tips = ""
    var events = ""
    var photographySpots = ""
    var souvenirShops = ""
    var crowdLevel = ""
    
    // Replace CLLocationCoordinate2D with separate latitude & longitude
    var latitude: Double = 0
    var longitude: Double = 0
    
    var imageData: Data?
    
    var mapCoordinates: CLLocationCoordinate2D {
        get { CLLocationCoordinate2D(latitude: latitude, longitude: longitude) }
        set {
            latitude = newValue.latitude
            longitude = newValue.longitude
        }
    }
}

// MARK: - ViewModel
class VisitingAreaViewModel: ObservableObject {
    @Published var areas: [VisitingArea] = [] {
        didSet {
            saveData()
        }
    }
    
    init() {
        loadData()
    }
    
    func saveData() {
        if let encoded = try? JSONEncoder().encode(areas) {
            UserDefaults.standard.set(encoded, forKey: "areas")
        }
    }
    
    func loadData() {
        if let data = UserDefaults.standard.data(forKey: "areas"),
           let decoded = try? JSONDecoder().decode([VisitingArea].self, from: data) {
            self.areas = decoded
        }
    }
    
    func delete(at offsets: IndexSet) {
        areas.remove(atOffsets: offsets)
    }
}




// MARK: - Image Picker
@available(iOS 15.0, *)
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) var dismiss
    
    func makeUIViewController(context: Context) -> some UIViewController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIViewControllerType, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker
        init(_ parent: ImagePicker) { self.parent = parent }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let img = info[.originalImage] as? UIImage {
                parent.image = img
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

// MARK: - Preview
@available(iOS 16.0, *)
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}





import SwiftUI
import MapKit

// MARK: - Add Screen with Icons
@available(iOS 15.0, *)
struct AddVisitingAreaView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var vm: VisitingAreaViewModel
    @State private var area = VisitingArea()
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 0, longitude: 0),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    @State private var showImagePicker = false
    @State private var selectedImage: UIImage?
    
    var body: some View {
        if #available(iOS 16.0, *) {
            NavigationStack {
                ScrollView {
                    VStack(spacing: 20) {
                        
                        // MARK: - Map
                        Map(coordinateRegion: $region, annotationItems: [area]) { _ in
                            MapMarker(coordinate: area.mapCoordinates)
                        }
                        .frame(height: 200)
                        .cornerRadius(15)
                        
                        // MARK: - Image Picker
                        Button(action: { showImagePicker.toggle() }) {
                            if let img = selectedImage {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 200)
                                    .cornerRadius(15)
                            } else {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 15)
                                        .stroke(style: StrokeStyle(lineWidth: 2, dash: [5]))
                                        .frame(height: 200)
                                    Label("Tap to select image", systemImage: "photo")
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                        .sheet(isPresented: $showImagePicker) {
                            ImagePicker(image: $selectedImage)
                        }
                        
                        // MARK: - Sections with 6 text fields each (with icons)
                        Group {
                            SectionWithIconsView(title: "Basic Info", fields: [
                                ("Name", "person.fill", $area.name),
                                ("Location", "mappin.and.ellipse", $area.location),
                                ("Description", "text.justify", $area.description),
                                ("City", "building.2.fill", $area.city),
                                ("Country", "globe", $area.country),
                                ("Region", "map.fill", $area.region)
                            ])
                            
                            SectionWithIconsView(title: "Visit Info", fields: [
                                ("Best Time", "clock.fill", $area.bestTimeToVisit),
                                ("Entry Fee", "dollarsign.circle.fill", $area.entryFee),
                                ("Opening Hours", "calendar", $area.openingHours),
                                ("Facilities", "wrench.fill", $area.facilities),
                                ("Activities", "figure.walk", $area.activities),
                                ("Nearby Attractions", "star.fill", $area.nearbyAttractions)
                            ])
                            
                            SectionWithIconsView(title: "Details", fields: [
                                ("Historical Significance", "book.fill", $area.historicalSignificance),
                                ("Average Stay", "hourglass", $area.averageStay),
                                ("Accessibility", "figure.wave", $area.accessibility),
                                ("Transportation", "car.fill", $area.transportation),
                                ("Safety Level", "shield.fill", $area.safetyLevel),
                                ("Food Options", "fork.knife", $area.foodOptions)
                            ])
                            
                            SectionWithIconsView(title: "Additional Info", fields: [
                                ("Accommodation Options", "bed.double.fill", $area.accommodationOptions),
                                ("Local Guides", "person.2.fill", $area.localGuides),
                                ("Weather", "cloud.sun.fill", $area.weather),
                                ("Flora & Fauna", "leaf.fill", $area.floraFauna),
                                ("Language", "text.bubble.fill", $area.language),
                                ("Culture", "paintpalette.fill", $area.culture)
                            ])
                            
                            SectionWithIconsView(title: "Tips & Events", fields: [
                                ("Tips", "lightbulb.fill", $area.tips),
                                ("Events", "calendar.circle.fill", $area.events),
                                ("Photography Spots", "camera.fill", $area.photographySpots),
                                ("Souvenir Shops", "bag.fill", $area.souvenirShops),
                                ("Crowd Level", "person.3.fill", $area.crowdLevel),
                                ("Latitude/Longitude", "location.fill", Binding(
                                    get: { "\(area.mapCoordinates.latitude), \(area.mapCoordinates.longitude)" },
                                    set: { value in
                                        let parts = value.split(separator: ",")
                                        if parts.count == 2,
                                           let lat = Double(parts[0].trimmingCharacters(in: .whitespaces)),
                                           let lon = Double(parts[1].trimmingCharacters(in: .whitespaces)) {
                                            area.mapCoordinates = CLLocationCoordinate2D(latitude: lat, longitude: lon)
                                            region.center = area.mapCoordinates
                                        }
                                    }
                                ))
                            ])
                        }
                    }
                    .padding()
                }
                .navigationTitle("Add Area")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            if let img = selectedImage {
                                area.imageData = img.jpegData(compressionQuality: 0.8)
                            }
                            vm.areas.append(area)
                            dismiss()
                        }
                    }
                }
            }
        } else {
            // Fallback on earlier versions
        }
    }
}

// MARK: - Section View with Icons
struct SectionWithIconsView: View {
    let title: String
    let fields: [(String, String, Binding<String>)] // (label, iconName, binding)
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
            
            ForEach(fields.indices, id: \.self) { index in
                HStack {
                    Image(systemName: fields[index].1)
                        .foregroundColor(.blue)
                        .frame(width: 25)
                    TextField(fields[index].0, text: fields[index].2)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(15)
    }
}



import SwiftUI
import MapKit

// MARK: - Detail View with Icons & Colors
struct VisitingAreaDetailView: View {
    let area: VisitingArea
    @State private var region: MKCoordinateRegion
    
    init(area: VisitingArea) {
        self.area = area
        _region = State(initialValue: MKCoordinateRegion(
            center: area.mapCoordinates,
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        ))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                
                // MARK: - Map
                Map(coordinateRegion: $region, annotationItems: [area]) { _ in
                    MapMarker(coordinate: area.mapCoordinates)
                }
                .frame(height: 220)
                .cornerRadius(15)
                .shadow(radius: 5)
                
                // MARK: - Image
                if let data = area.imageData, let img = UIImage(data: data) {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 220)
                        .cornerRadius(15)
                        .shadow(radius: 5)
                }
                
                // MARK: - Sections with icons & colors
                Group {
                    SectionDetailWithIconsView(title: "Basic Info", fields: [
                        ("Name", "person.fill", area.name),
                        ("Location", "mappin.and.ellipse", area.location),
                        ("Description", "text.justify", area.description),
                        ("City", "building.2.fill", area.city),
                        ("Country", "globe", area.country),
                        ("Region", "map.fill", area.region)
                    ], color: .blue.opacity(0.2))
                    
                    SectionDetailWithIconsView(title: "Visit Info", fields: [
                        ("Best Time", "clock.fill", area.bestTimeToVisit),
                        ("Entry Fee", "dollarsign.circle.fill", area.entryFee),
                        ("Opening Hours", "calendar", area.openingHours),
                        ("Facilities", "wrench.fill", area.facilities),
                        ("Activities", "figure.walk", area.activities),
                        ("Nearby Attractions", "star.fill", area.nearbyAttractions)
                    ], color: .green.opacity(0.2))
                    
                    SectionDetailWithIconsView(title: "Details", fields: [
                        ("Historical Significance", "book.fill", area.historicalSignificance),
                        ("Average Stay", "hourglass", area.averageStay),
                        ("Accessibility", "figure.wave", area.accessibility),
                        ("Transportation", "car.fill", area.transportation),
                        ("Safety Level", "shield.fill", area.safetyLevel),
                        ("Food Options", "fork.knife", area.foodOptions)
                    ], color: .orange.opacity(0.2))
                    
                    SectionDetailWithIconsView(title: "Additional Info", fields: [
                        ("Accommodation Options", "bed.double.fill", area.accommodationOptions),
                        ("Local Guides", "person.2.fill", area.localGuides),
                        ("Weather", "cloud.sun.fill", area.weather),
                        ("Flora & Fauna", "leaf.fill", area.floraFauna),
                        ("Language", "text.bubble.fill", area.language),
                        ("Culture", "paintpalette.fill", area.culture)
                    ], color: .purple.opacity(0.2))
                    
                    SectionDetailWithIconsView(title: "Tips & Events", fields: [
                        ("Tips", "lightbulb.fill", area.tips),
                        ("Events", "calendar.circle.fill", area.events),
                        ("Photography Spots", "camera.fill", area.photographySpots),
                        ("Souvenir Shops", "bag.fill", area.souvenirShops),
                        ("Crowd Level", "person.3.fill", area.crowdLevel),
                        ("Coordinates", "location.fill", "\(area.mapCoordinates.latitude), \(area.mapCoordinates.longitude)")
                    ], color: .pink.opacity(0.2))
                }
                
                // MARK: - Share Button
                Button(action: shareArea) {
                    Label("Share Area", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(15)
                        .shadow(radius: 3)
                }
            }
            .padding()
        }
        .navigationTitle(area.name)
    }
    
    func shareArea() {
        var text = """
        Visiting Area: \(area.name)
        Location: \(area.location), \(area.city), \(area.country)
        Description: \(area.description)
        """
        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        UIApplication.shared.windows.first?.rootViewController?.present(activityVC, animated: true)
    }
}

// MARK: - Section Detail View with Icons & Background Color
struct SectionDetailWithIconsView: View {
    let title: String
    let fields: [(String, String, String)] // (label, iconName, value)
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
            
            ForEach(fields.indices, id: \.self) { index in
                HStack(alignment: .top) {
                    Image(systemName: fields[index].1)
                        .foregroundColor(.blue)
                        .frame(width: 25)
                    VStack(alignment: .leading) {
                        Text(fields[index].0)
                            .font(.subheadline)
                            .bold()
                        Text(fields[index].2)
                            .font(.body)
                    }
                }
            }
        }
        .padding()
        .background(color)
        .cornerRadius(15)
        .shadow(radius: 2)
    }
}




import SwiftUI
import MapKit

@available(iOS 16.0, *)
struct ContentView: View {
    @StateObject var vm = VisitingAreaViewModel()
    @State private var showAdd = false
    @State private var searchText = ""
    
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 0, longitude: 0),
        span: MKCoordinateSpan(latitudeDelta: 10, longitudeDelta: 10)
    )
    
    var filteredAreas: [VisitingArea] {
        if searchText.isEmpty {
            return vm.areas
        } else {
            return vm.areas.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.city.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // MARK: - Map
                Map(coordinateRegion: $region, annotationItems: filteredAreas) { area in
                    MapAnnotation(coordinate: area.mapCoordinates) {
                        VStack {
                            Image(systemName: "mappin.circle.fill")
                                .foregroundColor(.red)
                                .font(.title2)
                            Text(area.name)
                                .font(.caption2)
                                .fixedSize()
                        }
                    }
                }
                .frame(height: 250)
                .cornerRadius(20)
                .shadow(radius: 5)
                .padding(.horizontal)
                
                // MARK: - List of Areas (Swipe to Delete)
                List {
                    ForEach(filteredAreas) { area in
                        NavigationLink(destination: VisitingAreaDetailView(area: area)) {
                            HStack(spacing: 15) {
                                if let data = area.imageData, let img = UIImage(data: data) {
                                    Image(uiImage: img)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 70, height: 70)
                                        .cornerRadius(12)
                                        .clipped()
                                } else {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color.gray.opacity(0.2))
                                            .frame(width: 70, height: 70)
                                        Image(systemName: "photo")
                                            .foregroundColor(.gray)
                                            .font(.title2)
                                    }
                                }
                                
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(area.name)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    Text(area.city)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                            }
                            .padding()
                        }
                        .listRowBackground(Color(.systemGroupedBackground))
                        .cornerRadius(12)
                    }
                    .onDelete { indexSet in
                        // Delete from main array
                        indexSet.forEach { index in
                            let areaToDelete = filteredAreas[index]
                            if let mainIndex = vm.areas.firstIndex(where: { $0.id == areaToDelete.id }) {
                                vm.areas.remove(at: mainIndex)
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .searchable(text: $searchText, prompt: "Search areas") // Search bar
            .navigationTitle("Visiting Areas")
            .toolbar {
                Button(action: { showAdd.toggle() }) {
                    Image(systemName: "plus")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
            .sheet(isPresented: $showAdd) {
                AddVisitingAreaView(vm: vm)
            }
        }
        .onAppear {
            if let first = vm.areas.first {
                region.center = first.mapCoordinates
            }
        }
    }
}
