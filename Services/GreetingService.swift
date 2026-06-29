import Foundation

public enum GreetingService {
    public static func dashboardGreetingKey(date: Date = Date(), calendar: Calendar = .current) -> String {
        let hour = calendar.component(.hour, from: date)

        if hour < 12 {
            return "dashboard.greeting.morning"
        }

        if hour < 18 {
            return "dashboard.greeting.afternoon"
        }

        return "dashboard.greeting.evening"
    }
}
