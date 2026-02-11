
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom::Model v1.0.0 {

	use Moo;

	use HPB::Tech::Test::Giacom::Constraints qw (CDR_Record);

	use namespace::clean;

	sub import_finish;
	sub import_record;
	sub import_start;
	sub search_caller_cdrs;
	sub search_callers_most_expensive_cdrs;
	sub search_recipient_cdrs;
	sub show_cdr;
	sub show_summary;

	sub import_csv {
		my ($self, $reader) = @_;

		my @failures;
		my $imported = 0;

		$self->import_start;

		while (my $record = $reader->next_record) {
			unless (CDR_Record->check ($record)) {
				push @failures, $record->{reference};
				next;
			}

			$self->import_record ($record);
			$imported++;
		}

		$self->import_finish;

		my $data = { imported => $imported };
		$data->{failures} = \ @failures
			if @failures
			;

		return $data;
	}

	__PACKAGE__;
}

__END__

=pod

=encoding utf8

=head1 NAME

HPB::Tech::Test::Giacom::Model - Interface-like base class for models

=head1 DESCRIPTION

Interface-like base class for models providing methods
to perform operations on persistent data.

Subclasses must implement the following methods.

=head1 QUERY PARAMETERS

Query methods accept following named parameters:

=over

=item * C<time_from> - only CDRs finished after this time

=item * C<time_to> - only CDRs started before this time

=item * C<type> - exact filter

=item * C<caller_id> - exact filter

=item * C<reference> - exact filter

=item * C<recipient> - exact filter

=item * C<order_by> - arrayref in format C<[ key =E<gt> order ]> where order is C<asc> or C<desc>

=item * C<limit> - when specified, returns only this number of records

=back

=head1 METHODS

=head2 import_finish

    $model->import_finish;

Finalizes the import process.

=head2 import_record

    $model->import_record ($record);

Imports a single C<CSV_Record> with C<call_date> and C<end_time>
coerced to their numeric representation.

=head2 import_start

    $model->import_start;

Prepares the model for importing records.

=head2 search_caller_cdrs

    my @cdrs = $model->search_caller_cdrs (
        caller_id => $caller_id,
        time_from => $time_from,
        time_to   => $time_to,
        maybe type => $type,
    );

Searches CDRs by caller.

Accepts query parameters:

=over

=item C<time_from>, mandatory

=item C<time_to>, mandatory

=item C<caller_id>, mandatory

=item C<type>, optional

=item C<recipient>, optional

=back

Implicit order by C<time_from> desc.

Returns empty list when nothing found.

=head2 search_callers_most_expensive_cdrs

    my @cdrs = $model->search_callers_most_expensive_cdrs (
        caller_id => $caller_id,
        time_from => $time_from,
        time_to   => $time_to,
        limit     => $limit,
        maybe type => $type,
    );

Searches most expensive CDRs by caller.

Accepts query parameters:

=over

=item C<time_from>, mandatory

=item C<time_to>, mandatory

=item C<caller_id>, mandatory

=item C<limit>, mandatory

=item C<type>, optional

=back

Implicit order by C<cost> desc.

Returns empty list when nothing found.

=head2 search_recipient_cdrs

    my @cdrs = $model->search_recipient_cdrs (
        recipient => $recipient,
        time_from => $time_from,
        time_to   => $time_to,
        maybe type => $type,
    );

Searches CDRs by recipient.

Accepts query parameters:

=over

=item C<time_from>, mandatory

=item C<time_to>, mandatory

=item C<recipient>, mandatory

=item C<type>, optional

=back

Implicit order by C<time_from> desc.

Returns empty list when nothing found.

=head2 show_cdr

    my $cdr = $model->show_cdr (
        reference => $reference,
    );

Fetches exact CDR by reference.

Returns C<undef> when nothing found.

=head2 show_summary

    my $summary = $model->show_summary (
        time_from => $time_from,
        time_to   => $time_to,
        maybe type => $type,
    );

Shows CDR summary for given time period.

Accepts query parameters:

=over

=item C<time_from>, mandatory

=item C<time_to>, mandatory

=item C<type>, optional

=back

=head1 AUTHOR

Branislav Zahradník

=cut
