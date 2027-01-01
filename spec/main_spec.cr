require "./spec_helper"

CLI_BIN = File.join(Dir.tempdir, "reqs-up-spec-#{Process.pid}")
CLI_CMD = Process.quote(CLI_BIN)
build_output = `crystal build src/main.cr --no-debug -o #{CLI_CMD} 2>&1`
raise "crystal build failed:\n#{build_output}" unless $?.success?

describe "main.cr CLI" do
  after_all { File.delete(CLI_BIN) if File.exists?(CLI_BIN) }

  describe "опция --version" do
    it "выводит версию и завершается с кодом 0" do
      expected_version = YAML.parse(File.read("shard.yml"))["version"].as_s
      output = `#{CLI_CMD} --version 2>&1`
      $?.success?.should be_true
      output.strip.should eq(expected_version)
    end
  end

  describe "опция --help" do
    it "выводит справку и завершается с кодом 0" do
      output = `#{CLI_CMD} --help 2>&1`
      $?.success?.should be_true
      output.should contain("Usage:")
      output.should contain("--help")
      output.should contain("--version")
      output.should contain("--dry-run")
      output.should contain("--file")
    end
  end

  describe "опция --dry-run" do
    it "выводит результат в stdout вместо записи в файл" do
      test_file = "spec/fixtures/requirements_dryrun.yml"
      yaml = <<-YAML
  ---
  - name: test
    src: https://github.com/evgkrsk/reqs-up.git
    version: 1.0.0
    scm: git
  YAML
      File.write(test_file, yaml)
      output = `#{CLI_CMD} --dry-run --file #{test_file} 2>&1`
      $?.success?.should be_true
      output.should contain("---")
      File.read(test_file).should contain("1.0.0")
      File.delete(test_file)
    end
  end

  describe "опция --file" do
    it "использует указанный файл вместо requirements.yml" do
      test_file = "spec/fixtures/requirements_custom.yml"
      yaml = <<-YAML
  ---
  - name: custom
    src: https://github.com/evgkrsk/reqs-up.git
    version: 1.0.0
    scm: git
  YAML
      File.write(test_file, yaml)
      output = `#{CLI_CMD} --dry-run --file #{test_file} 2>&1`
      $?.success?.should be_true
      output.should contain("custom")
      File.delete(test_file)
    end
  end

  describe "отсутствие файла" do
    it "завершается с кодом 3 когда файл не найден" do
      output = `#{CLI_CMD} --file spec/fixtures/nonexistent.yml 2>&1`
      $?.success?.should be_false
      $?.exit_code.should eq(3)
      output.should contain("not found")
    end
  end

  describe "некорректная опция" do
    it "завершается с кодом 1 при неизвестной опции" do
      output = `#{CLI_CMD} --invalid-option 2>&1`
      $?.success?.should be_false
      $?.exit_code.should eq(1)
      output.should contain("is not a valid option")
    end
  end

  describe "отсутствие аргумента для опции" do
    it "завершается с кодом 2 когда опции не хватает аргумента" do
      output = `#{CLI_CMD} --file 2>&1`
      $?.success?.should be_false
      $?.exit_code.should eq(2)
      output.should contain("is missing something")
    end
  end

  describe "опция --minor" do
    it "отображается в справке" do
      output = `#{CLI_CMD} --help 2>&1`
      output.should contain("--minor")
    end
  end

  describe "опция --patch" do
    it "отображается в справке" do
      output = `#{CLI_CMD} --help 2>&1`
      output.should contain("--patch")
    end
  end

  describe "взаимное исключение --minor и --patch" do
    it "завершается с ошибкой при использовании обоих флагов" do
      output = `#{CLI_CMD} -m -p --file spec/fixtures/requirements.yml 2>&1`
      $?.success?.should be_false
      $?.exit_code.should eq(1)
      output.should contain("mutually exclusive")
    end

    it "завершается с ошибкой при использовании обоих флагов в обратном порядке" do
      output = `#{CLI_CMD} --dry-run --file spec/fixtures/requirements_empty.yml -p -m 2>&1`
      $?.success?.should be_false
      $?.exit_code.should eq(1)
      output.should contain("mutually exclusive")
    end

    it "завершается с ошибкой при конфликте после повторного флага" do
      output = `#{CLI_CMD} --dry-run --file spec/fixtures/requirements_empty.yml -m -p -m 2>&1`
      $?.success?.should be_false
      $?.exit_code.should eq(1)
      output.should contain("mutually exclusive")
    end

    it "завершается с ошибкой при конфликте с повторным флагом в конце" do
      output = `#{CLI_CMD} --dry-run --file spec/fixtures/requirements_empty.yml -m -m -p 2>&1`
      $?.success?.should be_false
      $?.exit_code.should eq(1)
      output.should contain("mutually exclusive")
    end

    it "сообщает о конфликте до обработки --help" do
      output = `#{CLI_CMD} -m -p --help 2>&1`
      $?.success?.should be_false
      $?.exit_code.should eq(1)
      output.should contain("mutually exclusive")
      output.should_not contain("Usage:")
    end

    it "сообщает о конфликте до обработки --version" do
      expected_version = YAML.parse(File.read("shard.yml"))["version"].as_s
      output = `#{CLI_CMD} -m -p -v 2>&1`
      $?.success?.should be_false
      $?.exit_code.should eq(1)
      output.should contain("mutually exclusive")
      output.should_not contain(expected_version)
    end
  end

  describe "повторные флаги" do
    {"-m -m", "--minor --minor", "-m --minor", "-p -p", "--patch --patch", "-p --patch"}.each do |flags|
      it "принимает #{flags}" do
        output = `#{CLI_CMD} --dry-run --file spec/fixtures/requirements_empty.yml #{flags} 2>&1`
        $?.success?.should be_true
        $?.exit_code.should eq(0)
        output.should contain("--- []")
        output.should_not contain("mutually exclusive")
      end
    end

    it "не мешает обработке --help" do
      output = `#{CLI_CMD} -m -m --help 2>&1`
      $?.success?.should be_true
      $?.exit_code.should eq(0)
      output.should contain("Usage:")
    end

    it "не мешает обработке --version" do
      expected_version = YAML.parse(File.read("shard.yml"))["version"].as_s
      output = `#{CLI_CMD} -p -p -v 2>&1`
      $?.success?.should be_true
      $?.exit_code.should eq(0)
      output.should contain(expected_version)
    end
  end
end
