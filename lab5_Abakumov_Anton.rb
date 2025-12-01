class Ingredient
  attr_reader :name, :base_unit, :calories_per_unit

  def initialize(name, base_unit, calories_per_unit)
    @name = name
    @base_unit = base_unit
    @calories_per_unit = calories_per_unit.to_f
  end
end

module UnitConverter
  MASS_UNITS   = [:g, :kg].freeze
  VOLUME_UNITS = [:ml, :l].freeze
  COUNT_UNITS  = [:pcs].freeze

  def self.group_for(unit)
    return :mass   if MASS_UNITS.include?(unit)
    return :volume if VOLUME_UNITS.include?(unit)
    return :count  if COUNT_UNITS.include?(unit)
    raise "Невідома одиниця вимірювання: #{unit}"
  end

  def self.convert(qty, from_unit, to_unit)
    qty = qty.to_f
    return qty if from_unit == to_unit

    from_group = group_for(from_unit)
    to_group   = group_for(to_unit)

    if from_group != to_group
      raise "Неможливо конвертувати між масою та об'ємом (#{from_unit} → #{to_unit})"
    end

    case [from_unit, to_unit]
    when [:kg, :g]  then qty * 1000.0
    when [:g,  :kg] then qty / 1000.0
    when [:l,  :ml] then qty * 1000.0
    when [:ml, :l]  then qty / 1000.0
    else
      qty
    end
  end
end

class Recipe
  attr_reader :name, :steps, :items

  def initialize(name, steps, items)
    @name  = name
    @steps = steps
    @items = items
  end

  def need
    need_hash = Hash.new(0.0)

    @items.each do |item|
      ing  = item[:ingredient]
      qty  = item[:qty]
      unit = item[:unit]

      base_qty = UnitConverter.convert(qty, unit, ing.base_unit)
      need_hash[ing.name] += base_qty
    end

    need_hash
  end

  def calories
    @items.sum do |item|
      ing  = item[:ingredient]
      qty  = item[:qty]
      unit = item[:unit]

      base_qty = UnitConverter.convert(qty, unit, ing.base_unit)
      base_qty * ing.calories_per_unit
    end
  end
end

class Pantry
  def initialize(ingredient_map)
    @ingredient_map = ingredient_map
    @stock = Hash.new(0.0) 
  end

  def add(name, qty, unit)
    ing = @ingredient_map[name]
    raise "Невідомий інгредієнт в коморі: #{name}" unless ing

    base_qty = UnitConverter.convert(qty, unit, ing.base_unit)
    @stock[name] += base_qty
  end

  def available_for(name)
    @stock[name] || 0.0
  end
end

class Planner
  def self.plan(recipes, pantry, price_list)
    total_need = Hash.new(0.0)
    units      = {}

    recipes.each do |recipe|
      recipe.items.each do |item|
        ing  = item[:ingredient]
        qty  = item[:qty]
        unit = item[:unit]

        base_qty = UnitConverter.convert(qty, unit, ing.base_unit)
        total_need[ing.name] += base_qty
        units[ing.name] = ing.base_unit
      end
    end

    total_calories = recipes.sum(&:calories)
    total_cost     = 0.0
    lines          = []

    total_need.each do |name, need_qty|
      have_qty = pantry.available_for(name)
      deficit  = [need_qty - have_qty, 0.0].max
      unit     = units[name]
      price    = price_list[name] || 0.0
      cost     = deficit * price
      total_cost += cost

      lines << {
        name:    name,
        unit:    unit,
        need:    need_qty,
        have:    have_qty,
        deficit: deficit,
        cost:    cost
      }
    end

    {
      lines: lines,
      total_calories: total_calories,
      total_cost: total_cost
    }
  end
end

if __FILE__ == $0
  flour = Ingredient.new("борошно", :g,   3.64)
  milk  = Ingredient.new("молоко", :ml,   0.06)
  egg   = Ingredient.new("яйце",   :pcs, 72.0)
  pasta = Ingredient.new("паста",  :g,   3.5)
  sauce = Ingredient.new("соус",   :ml,  0.2)
  cheese= Ingredient.new("сир",    :g,   4.0)

  ingredients = {
    "борошно" => flour,
    "молоко"  => milk,
    "яйце"    => egg,
    "паста"   => pasta,
    "соус"    => sauce,
    "сир"     => cheese
  }

  pantry = Pantry.new(ingredients)
  pantry.add("борошно", 1,   :kg)   
  pantry.add("молоко",  0.5, :l)    
  pantry.add("яйце",    6,   :pcs)
  pantry.add("паста",   300, :g)
  pantry.add("сир",     150, :g)

  price_list = {
    "борошно" => 0.02,   
    "молоко"  => 0.015,  
    "яйце"    => 6.0,    
    "паста"   => 0.03,   
    "соус"    => 0.025,  
    "сир"     => 0.08    
  }

  omelette = Recipe.new(
    "Омлет",
    ["Змішати інгредієнти", "Посмажити на пательні"],
    [
      { ingredient: egg,   qty: 3,   unit: :pcs },
      { ingredient: milk,  qty: 100, unit: :ml  },
      { ingredient: flour, qty: 20,  unit: :g   }
    ]
  )

  pasta_recipe = Recipe.new(
    "Паста",
    ["Відварити пасту", "Додати соус і сир"],
    [
      { ingredient: pasta, qty: 200, unit: :g   },
      { ingredient: sauce, qty: 150, unit: :ml  },
      { ingredient: cheese,qty: 50,  unit: :g   }
    ]
  )

 plan = Planner.plan([omelette, pasta_recipe], pantry, price_list)

  plan[:lines].each do |line|
    puts "#{line[:name]} (#{line[:unit]}): " \
         "потрібно #{line[:need].round(2)}, " \
         "є #{line[:have].round(2)}, " \
         "дефіцит #{line[:deficit].round(2)}"
  end

  puts "total_calories: #{plan[:total_calories].round(2)}"
  puts "total_cost: #{plan[:total_cost].round(2)}"
end
