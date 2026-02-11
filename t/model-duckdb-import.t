
use v5.14;
use strict;

use require::relative q (./test-helper.pl);

use Path::Tiny;

use HPB::Tech::Test::Giacom::CSV::Reader;
use HPB::Tech::Test::Giacom::CSV::Source::File;
use HPB::Tech::Test::Giacom::Model::DuckDB;

subtest q (import workflow) => sub {
	my $model = model_duckdb_sample;

	my $parquet_file = $model->parquet_file;
	my $sth = $model->dbh->prepare (<<~"END_OF_STATEMENT");
		SELECT *
		FROM read_parquet ('$parquet_file')
		ORDER BY caller_id, call_date, recipient, reference
		END_OF_STATEMENT

	$sth->execute;

	my $rows = $sth->fetchall_arrayref;

	it q (should import 23 records)
		=> got    { scalar @$rows }
		=> expect => 23
		;

	$sth->finish;
};

had_no_warnings;
done_testing;
