
use v5.14;
use warnings;

use Syntax::Construct q (package-block);

package HPB::Tech::Test::Giacom::Model::DuckDB v1.0.0 {
	use Moo;

	use DBI;
	use DBD::DuckDB;

	use namespace::clean;

	BEGIN {
		extends q (HPB::Tech::Test::Giacom::Model::SQL);

		has db
			=> is       => ro
			=> lazy     => 1
			=> default  => sub { q (giacom-cdr) }
			;

		has db_file
			=> is       => ro
			=> lazy     => 1
			=> default  => sub { $_[0]->db . q (-staging.duckdb) }
			;

		has dbh
			=> is       => ro
			=> lazy     => 1
			=> default  => sub { DBI->connect (q (dbi:DuckDB:f=) . $_[0]->db_file) }
			;

		has parquet_file
			=> is       => ro
			=> lazy     => 1
			=> default  => sub { $_[0]->db . q (.parquet) }
			;

		has temporary_table
			=> is       => ro
			=> lazy     => 1
			=> default  => sub { q (import_) . $$ }
			;
	}

	sub cdr_table {
		my ($self) = @_;

		return qq (read_parquet ('${\ $self->parquet_file }'));
	}

	sub cdr_import_table {
		my ($self) = @_;

		return $self->temporary_table;
	}


	sub disconnect {
		my ($self) = @_;

		$self->dbh->disconnect
	}

	sub import_finish {
		my ($self) = @_;

		my $temporary_table = $self->temporary_table;
		my $parquet_file    = $self->parquet_file;

		$self->dbh->do (<<~"END_OF_STATEMENT");
			COPY $temporary_table TO '$parquet_file' (FORMAT PARQUET)
			END_OF_STATEMENT

		$self->dbh->do (<<~"END_OF_STATEMENT");
			DROP TABLE $temporary_table
			END_OF_STATEMENT

		return;
	}

	sub import_start {
		my ($self) = @_;

		my $temporary_table = $self->temporary_table;

		$self->dbh->do (<<~"END_OF_STATEMENT");
			CREATE TEMPORARY TABLE $temporary_table (
				call_date     BIGINT,
				call_finished BIGINT,
				call_started  BIGINT,
				caller_id     VARCHAR,
				cost          DECIMAL (10, 3),
				currency      VARCHAR (3),
				duration      INTEGER,
				end_time      INTEGER,
				recipient     VARCHAR,
				reference     VARCHAR,
				type          TINYINT
			)
			END_OF_STATEMENT

		return;
	}

	1;
}

__END__

=pod

=encoding utf8

=head1 NAME

HPB::Tech::Test::Giacom::Model::DuckDB - DuckDB model

=head1 SYNOPSIS

    my $model = HPB::Tech::Test::Giacom::Model::DuckDB::->new (
        db => q (my-db-name),
    );

=head1 DESCRIPTION

DuckDB model for importing CDR records.

=head1 METHODS

=head2 new

    my $model = HPB::Tech::Test::Giacom::Model::DuckDB::->new (
        dbh => $dbh,
    );

Creates new DuckDB model instance with database handle.

=head2 import_start

    $model->start_import;

Prepares for import. Currently empty for DuckDB.

=head2 import_record

    $model->import_record ($record);

Imports a single CSV record. The record must be a C<CSV_Record> with
C<call_date> and C<end_time> already coerced to numeric values.

=head2 import_finish

    $model->finish_import;

Finishes import. Currently empty for DuckDB.

=head1 AUTHOR

Branislav Zahradník

=cut
