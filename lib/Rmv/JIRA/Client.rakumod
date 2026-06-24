=begin pod

=head1 NAME

Rmv::JIRA::Client - JIRA REST API v3 client

=head1 SYNOPSIS

  use Rmv::JIRA::Client;

  my $jira = Rmv::JIRA::Client.from-env;
  my %issue = $jira.get-ticket('PROJ-123');
  my %search = $jira.search-tickets('project = PROJ ORDER BY created DESC');
  my %created = $jira.create-ticket(
      project   => { key => 'PROJ' },
      summary   => 'Fix the widget',
      issuetype => { name => 'Task' },
  );

=head1 DESCRIPTION

HTTP client for the JIRA REST API. Configure via C<JIRA_URL>, C<JIRA_EMAIL>,
and C<JIRA_TOKEN> environment variables, or pass credentials explicitly to C<new>.

=end pod

unit class Rmv::JIRA::Client;

use JSON::Tiny;
use HTTP::UserAgent;
use HTTP::Request;
use URI;
use MIME::Base64;
use Rmv::JIRA::Api;

has Str $.server-url is required;
has Str $.email is required;
has Str $.token is required;
has $.ua where *.can('request') = HTTP::UserAgent.new(:timeout(30));

submethod TWEAK {
    $!server-url = $!server-url.subst(/ '/' $ /, '');
}

#| Build a client from C<JIRA_URL>, C<JIRA_EMAIL>, and C<JIRA_TOKEN>.
method from-env(::?CLASS: --> ::?CLASS) {
    my $url   = %*ENV<JIRA_URL>;
    my $email = %*ENV<JIRA_EMAIL>;
    my $token = %*ENV<JIRA_TOKEN>;
    unless $url && $email && $token {
        die 'Missing JIRA_URL, JIRA_EMAIL, or JIRA_TOKEN environment variables.';
    }
    ::?CLASS.new(:server-url($url), :$email, :$token);
}

#| Basic auth header value for API requests (email:token, base64-encoded).
method auth-header(--> Str) {
    'Basic ' ~ MIME::Base64.encode-str("$!email:$!token", :oneline);
}

#| Issue JSON for C<$key> via C<GET /rest/api/3/issue/{key}>.
#| Returns all fields by default; pass C<:fields> to restrict.
#| The response includes a C<names> key mapping field IDs to display names.
method get-ticket(Str $key, :@fields --> Hash) {
    my %params = expand => 'names';
    %params<fields> = @fields ?? @fields.join(',') !! '*all';
    self.request("/rest/api/3/issue/$key", :%params);
}

constant DEFAULT-SEARCH-FIELDS = <
    summary description status assignee reporter priority created updated
>;

#| Search issues with JQL via C<POST /rest/api/3/search/jql>.
method search-tickets(
    Str $jql,
    :@fields = DEFAULT-SEARCH-FIELDS,
    Int :$max-results = 50,
    Str :$next-page-token,
--> Hash) {
    my %body = jql => $jql, maxResults => $max-results, fields => @fields;
    %body<nextPageToken> = $next-page-token if $next-page-token.defined;
    self.request('/rest/api/3/search/jql', :method<POST>, :body(%body));
}

#| Search for direct child issues of C<$key> via C<parent = "$key">.
method get-children(Str $key, Int :$max-results = 50 --> Hash) {
    self.search-tickets(qq[parent = "$key"], :$max-results);
}

#| Create an issue via C<POST /rest/api/2/issue/>.
#| Pass JIRA field values as named arguments; wrapped as C<{ fields => ... }>.
method create-ticket(:%fields --> Hash) {
    self.request('/rest/api/2/issue/', :method<POST>, :body({ fields => %fields }));
}

#| Perform an authenticated JSON request against the JIRA API.
method request(
    Str $endpoint,
    Str :$method = 'GET',
    :$body,
    :%params,
--> Hash) {
    my $path = $endpoint.starts-with('/') ?? $endpoint !! "/$endpoint";
    my $uri  = URI.new("$!server-url$path");
    $uri.query-form(|%params) if %params;

    my %headers = Accept => 'application/json', 'User-Agent' => 'Rmv-JIRA',
                  Authorization => self.auth-header;
    my $response = do if $method.uc eq 'POST' {
        my $req = HTTP::Request.new(POST => $uri, |%headers);
        if $body.defined {
            my $content = $body ~~ Hash ?? to-json($body) !! $body;
            $req.field(|{'Content-Type' => 'application/json'});
            $req.add-content($content);
        }
        $!ua.request($req);
    }
    else {
        my $req = HTTP::Request.new(GET => $uri, |%headers);
        $!ua.request($req);
    };
    unless $response.is-success {
        die X::Rmv::JIRA::Api.new(
            :status($response.code),
            :status-text(''),
            :body($response.content // ''),
        );
    }
    from-json($response.content);
}
