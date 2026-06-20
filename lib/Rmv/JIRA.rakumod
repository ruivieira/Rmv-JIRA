=begin pod

=head1 NAME

Rmv::JIRA - JIRA REST API client for Raku

=head1 SYNOPSIS

=begin code :lang<raku>

use Rmv::JIRA::Client;

my $jira = Rmv::JIRA::Client.from-env;
my %issue = $jira.get-ticket('PROJ-123');

=end code

=head1 DESCRIPTION

Rmv::JIRA provides a thin client for the JIRA REST API v3. See
L<Rmv::JIRA::Client> for the main API.

=head1 AUTHOR

Rui Vieira <ruidevieira@googlemail.com>

=head1 COPYRIGHT AND LICENSE

Copyright 2026 Rui Vieira

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the LICENSE file for the full license text.

=end pod

unit module Rmv::JIRA;

use Rmv::JIRA::Api;
use Rmv::JIRA::Client;

our $Client  is export(:DEFAULT) = Rmv::JIRA::Client;
our $ApiError is export(:DEFAULT) = X::Rmv::JIRA::Api;
