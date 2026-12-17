# frozen_string_literal: true

require 'tsort'
require 'test/unit'
require 'rbs/unit_test'

module TSortTypeTestHelper
  class Graph
    include TSort

    def initialize(graph)
      @graph = graph
    end

    def tsort_each_node(&block)
      @graph.each_key(&block)
    end

    def tsort_each_child(node, &block)
      @graph.fetch(node).each(&block)
    end
  end

  GRAPH = { 1 => [2, 3], 2 => [3], 3 => [], 4 => [] }.freeze

  def graph
    Graph.new(GRAPH)
  end

  def each_node
    ->(&block) { GRAPH.each_key(&block) }
  end

  def each_child
    ->(node, &block) { GRAPH.fetch(node).each(&block) }
  end
end

class TSortSingletonTest < Test::Unit::TestCase
  include RBS::UnitTest::TypeAssertions
  include TSortTypeTestHelper

  library 'tsort'
  testing 'singleton(::TSort)'

  def test_tsort
    assert_send_type '(^() { (Integer) -> void } -> void, ^(Integer) { (Integer) -> void } -> void) -> Array[Integer]',
                     TSort, :tsort, each_node, each_child
    assert_send_type '(Method, Method) -> Array[Integer]',
                     TSort, :tsort, graph.method(:tsort_each_node), graph.method(:tsort_each_child)
  end

  def test_tsort_each
    assert_send_type '(^() { (Integer) -> void } -> void, ^(Integer) { (Integer) -> void } -> void) { (Integer) -> void } -> void',
                     TSort, :tsort_each, each_node, each_child do |_| end
    assert_send_type '(^() { (Integer) -> void } -> void, ^(Integer) { (Integer) -> void } -> void) -> Enumerator[Integer, void]',
                     TSort, :tsort_each, each_node, each_child
  end

  def test_strongly_connected_components
    assert_send_type '(^() { (Integer) -> void } -> void, ^(Integer) { (Integer) -> void } -> void) -> Array[Array[Integer]]',
                     TSort, :strongly_connected_components, each_node, each_child
  end

  def test_each_strongly_connected_component
    assert_send_type '(^() { (Integer) -> void } -> void, ^(Integer) { (Integer) -> void } -> void) { (Array[Integer]) -> void } -> void',
                     TSort, :each_strongly_connected_component, each_node, each_child do |_| end
    assert_send_type '(^() { (Integer) -> void } -> void, ^(Integer) { (Integer) -> void } -> void) -> Enumerator[Array[Integer], void]',
                     TSort, :each_strongly_connected_component, each_node, each_child
  end

  def test_each_strongly_connected_component_from
    assert_send_type '(Integer, ^(Integer) { (Integer) -> void } -> void) { (Array[Integer]) -> void } -> void',
                     TSort, :each_strongly_connected_component_from, 1, each_child do |_| end
    assert_send_type '(Integer, ^(Integer) { (Integer) -> void } -> void) -> Enumerator[Array[Integer], void]',
                     TSort, :each_strongly_connected_component_from, 1, each_child
  end

  def test_constants
    assert_const_type 'String', 'TSort::VERSION'
  end
end

class TSortInstanceTest < Test::Unit::TestCase
  include RBS::UnitTest::TypeAssertions
  include TSortTypeTestHelper

  library 'tsort'
  testing '::TSort[Integer]'

  def test_tsort
    assert_send_type '() -> Array[Integer]',
                     graph, :tsort
  end

  def test_tsort_each
    assert_send_type '() { (Integer) -> void } -> void',
                     graph, :tsort_each do |_| end
    assert_send_type '() -> Enumerator[Integer, void]',
                     graph, :tsort_each
  end

  def test_strongly_connected_components
    assert_send_type '() -> Array[Array[Integer]]',
                     graph, :strongly_connected_components
  end

  def test_each_strongly_connected_component
    assert_send_type '() { (Array[Integer]) -> void } -> void',
                     graph, :each_strongly_connected_component do |_| end
    assert_send_type '() -> Enumerator[Array[Integer], void]',
                     graph, :each_strongly_connected_component
  end

  def test_each_strongly_connected_component_from
    assert_send_type '(Integer) { (Array[Integer]) -> void } -> void',
                     graph, :each_strongly_connected_component_from, 1 do |_| end
    assert_send_type '(Integer) -> Enumerator[Array[Integer], void]',
                     graph, :each_strongly_connected_component_from, 1
  end
end
