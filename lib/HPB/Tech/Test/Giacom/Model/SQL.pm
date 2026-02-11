
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom::Model::SQL v1.0.0 {
	use Moo;

	use PerlX::Maybe qw (maybe);
	use SQL::Abstract;

	use namespace::clean;

	BEGIN {
		extends q (HPB::Tech::Test::Giacom::Model);
	}

	sub cdr_table;
	sub cdr_import_table;

	sub _query_time_period {
		my ($self, $query) = @_;

		return
			unless exists $query->{time_from}
			;

		return (
			call_finished => { q (<)  => $query->{time_to} },
			call_started  => { q (>=) => $query->{time_from} },
		);
	}

	sub _sql_abstract {
		state $sql_abstract = SQL::Abstract::->new;
	}

	sub _select {
		my ($self, %args) = @_;

		my $parquet_file = $self->parquet_file;

		my ($query, @binds) = _sql_abstract->select (
			$self->cdr_table,
			$args{select} // q (*),
			$args{where},
			$args{order_by},
		);

		if (my $limit = $args{limit}) {
			$query .= qq ( LIMIT $limit);
		}

		my $sth = $self->dbh->prepare ($query);
		$sth->execute (@binds);

		my $found = $sth->fetchall_arrayref ({});

		$sth->finish;

		return @$found;
	}

	sub cdr_summary {
		my ($self, %args) = @_;

		my ($summary) = $self->_select (
			select => [
				q (COUNT (*) AS count),
				q (SUM (duration) AS duration),
			],
            where => {
				$self->_query_time_period (\ %args),
				maybe type => $args{type}
			},
		);

		$summary->{count}    //= 0;
		$summary->{duration} //= 0;

		return $summary;
	}

	sub import_record {
		my ($self, $record) = @_;

		my $cdr_import_table = $self->cdr_import_table;

		$self->dbh->do (
			qq (INSERT INTO $cdr_import_table VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)),
			undef,
			$record->{call_date},
			$record->{call_finished},
			$record->{call_started},
			$record->{caller_id},
			$record->{cost},
			$record->{currency},
			$record->{duration},
			$record->{end_time},
			$record->{recipient},
			$record->{reference},
			$record->{type},
		);

		return;
	}

	sub list_cdrs {
		my ($self, %args) = @_;

		return $self->_select (
			where => {
				$self->_query_time_period (\ %args),
				maybe caller_id => $args{caller_id},
				maybe recipient => $args{recipient},
				maybe type      => $args{type},
			},
			maybe order_by => $args{order_by},
			maybe limit    => $args{limit},
		);
	}

	sub list_expensive_calls {
		my ($self, %args) = @_;

		return $self->_select (
			where => {
				cost => { q (>) => 0 },
				$self->_query_time_period (\ %args),
				maybe caller_id => $args{caller_id},
				maybe recipient => $args{recipient},
				maybe type      => $args{type},
			},
			limit    => $args{limit},
			order_by => [
				{ -desc => q (cost) },
				{ -asc  => q (call_started) },
				{ -asc  => q (caller_id) },
			],
		);
	}

	sub show_cdr {
		my ($self, %args) = @_;

		my ($cdr) = $self->_select (
			where => { reference => $args{reference} }
		);

		return $cdr;
	}

	1;
}

__END__

=pod

=encoding utf8

=head1 NAME

HPB::Tech::Test::Giacom::Model::SQL - Abstract SQL model

=head1 DESCRIPTION

Model implements model methods using SQL.

=head1 ABSTRACT METHODS

=head2 cdr_table

Expression for C<FROM> clause.

=head2 cdr_import_table

Model supports workflow when import is done into different table which
which is later merged into C<cdr_table>.

=head1 AUTHOR

Branislav Zahradník

=cut
