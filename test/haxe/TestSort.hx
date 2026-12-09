import utest.Test;
import utest.Assert;

class SortData
{
   public var value:Int;
   public var id:Int;
   static var ids = 0;

   public function new()
   {
      value = Std.int(Math.random()*500);
      id = ids++;
   }
}

class TestSort extends Test
{
   // Arrays stored by value (Int, Float): in order, and stable
   public function testValues()
   {
      var count = 10000;

      // the key is the low part; the high part is the position before the sort
      var ints = [for(i in 0...count) ((i*7919) % 100) + i*100];
      ints.sort( function(a,b) return (a % 100) - (b % 100) );
      var ok = ints.length == count;
      for(i in 1...ints.length)
      {
         var a = ints[i-1], b = ints[i];
         if (a % 100 > b % 100 || (a % 100 == b % 100 && a >= b))
            ok = false;
      }
      Assert.isTrue(ok);

      var floats = [for(i in 0...count) ((i*7919) % 100) + i*100.0];
      floats.sort( function(a,b) return Std.int(a % 100) - Std.int(b % 100) );
      ok = floats.length == count;
      for(i in 1...floats.length)
      {
         var a = floats[i-1], b = floats[i];
         if (a % 100 > b % 100 || (a % 100 == b % 100 && a >= b))
            ok = false;
      }
      Assert.isTrue(ok);

      var one = [5];
      one.sort( function(a,b) return a - b );
      Assert.equals( 5, one[0] );
      var none = new Array<Int>();
      none.sort( function(a,b) return a - b );
      Assert.equals( 0, none.length );
   }

   public function testObjects()
   {
      var tests = new Array<SortData>();
      for(i in 0...100000)
         tests.push( new SortData() );

      var sorted = tests.copy();
      sorted.sort( function(a,b) return a.value - b.value );

      for(i in 1...sorted.length)
      {
         if (sorted[i].value < sorted[i-1].value)
            throw "Index out of order";
         if (sorted[i].value == sorted[i-1].value &&
               sorted[i].id <= sorted[i-1].id )
            throw "Not stable sort";
      }

      var sorted = tests.copy();
      var compares = 0;
      sorted.sort( function(a,b) {
          // Churn some GC
          var array = new Array<Int>();
          compares++;
          array.push(a.value);
          array.push(b.value);
          return array[0] < array[1] ? 1 : array[0] > array[1] ? -1 : 0;
       });

      //Sys.println("\nCompares per log elements:" + (compares/(tests.length*Math.log(tests.length))));

      for(i in 1...sorted.length)
      {
         if (sorted[i].value > sorted[i-1].value)
            throw "Index out of order";
         if (sorted[i].value == sorted[i-1].value &&
               sorted[i].id <= sorted[i-1].id )
            throw "Not stable sort";
      }

      Assert.pass();
   }
}

