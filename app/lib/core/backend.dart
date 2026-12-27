/// The server, from build settings (`--dart-define`). Neither value is secret.
/// Without them nothing that needs a server is offered.
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
const hasBackend = supabaseUrl != '' && supabaseKey != '';
