use Test::More;

use strict;
use warnings;
use utf8;
use FindBin;
use lib 't/lib';

use File::Temp;

use SPVM 'TestCase::Sys::IO';
use SPVM 'TestCase::Sys';
use SPVM 'Sys::IO';
use SPVM 'Sys::OS';
use Encode 'encode', 'decode';
use IO::Poll;

my $api = SPVM::api();

my $start_memory_blocks_count = $api->get_memory_blocks_count;

my $test_dir = "$FindBin::Bin";
SPVM::TestCase::Sys->SET_TEST_DIR($test_dir);

my $test_tmp_dir = File::Temp->newdir;
SPVM::TestCase::Sys->SET_TEST_TMP_DIR("$test_tmp_dir");

{
  my $tmp_dir = File::Temp->newdir;
  ok(SPVM::TestCase::Sys::IO->open("$tmp_dir"));
}
ok(SPVM::TestCase::Sys::IO->read);
ok(SPVM::TestCase::Sys::IO->sysread);
ok(SPVM::TestCase::Sys::IO->sysread_pipe);
ok(SPVM::TestCase::Sys::IO->lseek);
ok(SPVM::TestCase::Sys::IO->close);
{
  my $tmp_dir = File::Temp->newdir;
  ok(SPVM::TestCase::Sys::IO->write("$tmp_dir"));
}
ok(SPVM::TestCase::Sys::IO->fopen);
ok(SPVM::TestCase::Sys::IO->fdopen);
ok(SPVM::TestCase::Sys::IO->fread);
ok(SPVM::TestCase::Sys::IO->feof);
ok(SPVM::TestCase::Sys::IO->ferror);
ok(SPVM::TestCase::Sys::IO->clearerr);
ok(SPVM::TestCase::Sys::IO->getc);
ok(SPVM::TestCase::Sys::IO->fgets);
{
  my $tmp_dir = File::Temp->newdir;
  ok(SPVM::TestCase::Sys::IO->fwrite("$tmp_dir"));
}
ok(SPVM::TestCase::Sys::IO->fseek);
ok(SPVM::TestCase::Sys::IO->ftell);
ok(SPVM::TestCase::Sys::IO->fflush);
ok(SPVM::TestCase::Sys::IO->fclose);

if ($^O eq 'MSWin32') {
  eval { SPVM::Sys::IO->flock(0, 0) };
  like($@, qr|not supported|);
}
else {
  ok(SPVM::TestCase::Sys::IO->flock);
}

{
  my $tmp_dir = File::Temp->newdir;
  ok(SPVM::TestCase::Sys::IO->mkdir("$tmp_dir"));
}

{
  my $tmp_dir = File::Temp->newdir;
  ok(SPVM::TestCase::Sys::IO->umask("$tmp_dir"));
}

{
  my $tmp_dir = File::Temp->newdir;
  ok(SPVM::TestCase::Sys::IO->rmdir("$tmp_dir"));
}

{
  my $tmp_dir = File::Temp->newdir;
  ok(SPVM::TestCase::Sys::IO->unlink("$tmp_dir"));
}

{
  my $tmp_dir = File::Temp->newdir;
  ok(SPVM::TestCase::Sys::IO->rename("$tmp_dir"));
}

{
  my $tmp_dir = File::Temp->newdir;
  ok(SPVM::TestCase::Sys::IO->fileno("$tmp_dir"));
}

{
  ok(SPVM::TestCase::Sys::IO->getcwd);
}

{
  ok(SPVM::TestCase::Sys::IO->getdcwd);
}

ok(SPVM::TestCase::Sys::IO->realpath);

{
  my $tmp_dir = File::Temp->newdir;
  ok(SPVM::TestCase::Sys::IO->chmod("$tmp_dir"));
}

if ($^O eq 'MSWin32') {
  eval { SPVM::Sys::IO->chown(undef, 0, 0) };
  like($@, qr|not supported|);
}
else {
  my $tmp_dir = File::Temp->newdir;
  ok(SPVM::TestCase::Sys::IO->chown("$tmp_dir"));
}

ok(SPVM::TestCase::Sys::IO->readline);

ok(SPVM::TestCase::Sys::IO->ungetc);

unless ($^O eq 'MSWin32') {
  ok(SPVM::TestCase::Sys::IO->fsync);
}

ok(SPVM::TestCase::Sys::IO->setvbuf);

ok(SPVM::TestCase::Sys::IO->setbuf);

ok(SPVM::TestCase::Sys::IO->setbuffer);

ok(SPVM::TestCase::Sys::IO->setlinebuf);

ok(SPVM::TestCase::Sys::IO->freopen);

{
  my $tmp_dir = File::Temp->newdir;
  ok(SPVM::TestCase::Sys::IO->truncate("$tmp_dir"));
}

{
  my $tmp_dir = File::Temp->newdir;
  ok(SPVM::TestCase::Sys::IO->ftruncate("$tmp_dir"));
}

# Directory stream system calls
{
  # opendir
  {
    ok(SPVM::TestCase::Sys::IO->opendir);
  }
  
  # readdir
  {
    ok(SPVM::TestCase::Sys::IO->readdir);
  }
  
  # seekdir
  {
    ok(SPVM::TestCase::Sys::IO->seekdir);
  }
  
  # telldir
  {
    ok(SPVM::TestCase::Sys::IO->telldir);
  }
  
  # rewinddir
  {
    ok(SPVM::TestCase::Sys::IO->rewinddir);
  }
  
  # closedir
  {
    ok(SPVM::TestCase::Sys::IO->closedir);
  }
}

# fcntl
{
  ok(SPVM::TestCase::Sys::IO->fcntl);
}

# stdin
{
  ok(SPVM::TestCase::Sys::IO->stdin);
}

# stdout
{
  ok(SPVM::TestCase::Sys::IO->stdout);
}

# stderr
{
  ok(SPVM::TestCase::Sys::IO->stderr);
}

# spvm_stdin
{
  ok(SPVM::TestCase::Sys::IO->spvm_stdin);
}

# spvm_stdout
{
  ok(SPVM::TestCase::Sys::IO->spvm_stdout);
}

# spvm_stderr
{
  ok(SPVM::TestCase::Sys::IO->spvm_stderr);
}

ok(SPVM::TestCase::Sys::IO->access);
ok(SPVM::TestCase::Sys::IO->dup);
ok(SPVM::TestCase::Sys::IO->dup2);
ok(SPVM::TestCase::Sys::IO->pipepair);

sub is_same_file {
    my ($path1, $path2) = @_;
    my @st1 = stat($path1);
    my @st2 = stat($path2);
    return (@st1 && @st2 && $st1[0] == $st1[0] && $st1[1] == $st2[1]);
}

# realpath
{
  {
    my $file_empty = "t/ftest/file_empty.txt";
    ok(is_same_file(SPVM::Sys::IO->realpath($file_empty), Cwd::realpath($file_empty)));
  }
  
  {
    my $dir = "t/ftest";
    ok(is_same_file(SPVM::Sys::IO->realpath($dir), Cwd::realpath($dir)));
  }
  {
    my $file_not_exists = "t/ftest/not_exists.txt";
    eval { SPVM::Sys::IO->realpath($file_not_exists); };
    ok($@);
  }
  
  {
    my $path = 't/Sys.t';
    my $ret = SPVM::Sys::IO->realpath($path);
    my $expected = Cwd::realpath($path);
    ok(is_same_file($ret, $expected));
  }
  {
    my $path = 't/lib/../Sys.t';
    my $ret = SPVM::Sys::IO->realpath($path);
    my $expected = Cwd::realpath($path);
    ok(is_same_file($ret, $expected));
  }
  {
    my $path = 't';
    my $ret = SPVM::Sys::IO->realpath($path);
    my $expected = Cwd::realpath($path);
    ok(is_same_file($ret, $expected));
  }
  {
    my $path = 't/';
    my $ret = SPVM::Sys::IO->realpath($path);
    my $expected = Cwd::realpath($path);
    ok(is_same_file($ret, $expected));
  }
  {
    my $path = 't//';
    my $ret = SPVM::Sys::IO->realpath($path);
    my $expected = Cwd::realpath($path);
    ok(is_same_file($ret, $expected));
  }
  {
    my $path = '/';
    my $ret = SPVM::Sys::IO->realpath($path);
    my $expected = Cwd::realpath($path);
    ok(is_same_file($ret, $expected));
  }
  {
    my $path = "$FindBin::Bin";
    my $ret = SPVM::Sys::IO->realpath($path);
    my $expected = Cwd::realpath($path);
    ok(is_same_file($ret, $expected));
  }
  
  if ($^O eq 'MSWin32') {
    {
      my $path = "t\\Sys.t";
      my $ret = SPVM::Sys::IO->realpath($path);
      my $expected = Cwd::realpath($path);
      ok(is_same_file($ret, $expected));
    }
    {
      my $path = "t\\lib\\..\\Sys.t";
      my $ret = SPVM::Sys::IO->realpath($path);
      my $expected = Cwd::realpath($path);
      ok(is_same_file($ret, $expected));
    }
    {
      my $path = "t";
      my $ret = SPVM::Sys::IO->realpath($path);
      my $expected = Cwd::realpath($path);
      ok(is_same_file($ret, $expected));
    }
    {
      my $path = "t\\";
      my $ret = SPVM::Sys::IO->realpath($path);
      my $expected = Cwd::realpath($path);
      ok(is_same_file($ret, $expected));
    }
    {
      my $path = "t\\\\";
      my $ret = SPVM::Sys::IO->realpath($path);
      my $expected = Cwd::realpath($path);
      ok(is_same_file($ret, $expected));
    }
    {
      my $path = '\\';
      my $ret = SPVM::Sys::IO->realpath($path);
      my $expected = Cwd::realpath($path);
      ok(is_same_file($ret, $expected));
    }
  }
}

# getdcwd
if (SPVM::Sys::OS->is_windows) {
  {
    my $expected = Cwd::getdcwd();
    is(SPVM::Sys::IO->getdcwd(0), $expected);
  }
}
else {
  diag "[Test Skip]Sys::IO#getdcwd is not supported in this system.";
}

# getcwd
{
  my $expected;
  if (SPVM::Sys::OS->is_windows) {
    require Win32;
    $expected = Win32::GetCwd();
  }
  else {
    $expected = Cwd::getcwd();
  }
  is(SPVM::Sys::IO->getcwd, $expected);
}

# Sys
{
  ok(SPVM::TestCase::Sys->open);
  ok(SPVM::TestCase::Sys->sysopen);
  ok(SPVM::TestCase::Sys->socket);
  ok(SPVM::TestCase::Sys->pipe);

  {
    my $tmp_dir = File::Temp->newdir;
    ok(SPVM::TestCase::Sys->mkdir("$tmp_dir"));
  }

  {
    my $tmp_dir = File::Temp->newdir;
    ok(SPVM::TestCase::Sys->umask("$tmp_dir"));
  }

  {
    my $tmp_dir = File::Temp->newdir;
    ok(SPVM::TestCase::Sys->rmdir("$tmp_dir"));
  }

  {
    my $tmp_dir = File::Temp->newdir;
    ok(SPVM::TestCase::Sys->chmod("$tmp_dir"));
  }

  {
    my $tmp_dir = File::Temp->newdir;
    ok(SPVM::TestCase::Sys->unlink("$tmp_dir"));
  }

  {
    my $tmp_dir = File::Temp->newdir;
    ok(SPVM::TestCase::Sys->rename("$tmp_dir"));
  }

  # Directory stream system calls
  {
    # opendir
    {
      ok(SPVM::TestCase::Sys->opendir);
    }
    
    # readdir
    {
      ok(SPVM::TestCase::Sys->readdir);
    }
    
    # seekdir
    {
      ok(SPVM::TestCase::Sys->seekdir);
    }
    
    # telldir
    {
      ok(SPVM::TestCase::Sys->telldir);
    }
    
    # rewinddir
    {
      ok(SPVM::TestCase::Sys->rewinddir);
    }
    
    # closedir
    {
      ok(SPVM::TestCase::Sys->closedir);
    }
  }
  
  ok(SPVM::TestCase::Sys->ioctl);
}

SPVM::TestCase::Sys->SET_TEST_DIR(undef);

$api->destroy_runtime_permanent_vars;

my $end_memory_blocks_count = $api->get_memory_blocks_count;
is($end_memory_blocks_count, $start_memory_blocks_count);

done_testing;

sub file_name {
  my ($file_name) = @_;
  
  if ($^O eq 'MSWin32') {
    $file_name = encode('cp932', $file_name);
  }
  else {
    $file_name = encode('UTF-8', $file_name);
  }
  return $file_name;
}
