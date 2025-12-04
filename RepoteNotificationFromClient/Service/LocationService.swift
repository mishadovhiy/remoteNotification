//
//  LocationService.swift
//  RepoteNotificationFromClient
//
//  Created by Mykhailo Dovhyi on 16.10.2025.
//

import CoreLocation
import Foundation

class LocationService: NSObject, ObservableObject {
    @Published var lastCoordinate: CLLocationCoordinate2D?
    
    override init() {
        super.init()
        let locationManager = CLLocationManager()
        locationManager.requestWhenInUseAuthorization()

        locationManager.delegate = self
        locationManager.startUpdatingLocation()
    }
}

extension LocationService: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        print(locations.last?.coordinate, " htrfed")
        self.lastCoordinate = locations.last?.coordinate
    }
}
