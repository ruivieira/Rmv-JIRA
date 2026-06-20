#| Structured error for non-success JIRA API responses.
unit class X::Rmv::JIRA::Api is Exception;

has Int $.status;
has Str $.status-text;
has Str $.body;

method message {
    "JIRA API request failed: $!status $!status-text - $!body"
}
