import Foundation
import Supabase

enum SupabaseConfig {
    // Replace with your actual Supabase project URL and anon key
    static let supabaseURL = URL(string: "YOUR_SUPABASE_URL")!
    static let supabaseKey = "YOUR_SUPABASE_ANON_KEY"

    static let client = SupabaseClient(
        supabaseURL: supabaseURL,
        supabaseKey: supabaseKey
    )
}
