timers = {}

function after(time, func)
  local t = {time = time, elapsed = 0, func = func, repeating = false}
  table.insert(timers, t)
  return t
end

function every(time, func)
  local t = {time = time, elapsed = 0, func = func, repeating = true}
  table.insert(timers, t)
  return t
end

function cancel(t)
  t.dead = true
end

function updateTimers(dt)
  for i = #timers, 1, -1 do
    local t = timers[i]
    if t.dead then
      table.remove(timers, i)
    else
      t.elapsed = t.elapsed + dt
      if t.elapsed >= t.time then
        t.func()
        if t.repeating then
          t.elapsed = t.elapsed - t.time
        else
          table.remove(timers, i)
        end
      end
    end
  end
end

function love.load()
  math.randomseed(os.time())
  shots = {}
  points = 0
  stopped = false
  game_time = 20
  time_left = game_time

  player = {x = 400, y = 300}
  enemy = {x = 100, y = 200}
  enemy.x = math.random(0, love.graphics.getWidth())
  enemy.y = math.random(0, love.graphics.getHeight())
  shot = love.audio.newSource("sfx/shot.wav", "static")
  distance = 0

  font = love.graphics.newFont(45)

  every(5, function()
    enemy.x = math.random(0, love.graphics.getWidth())
    enemy.y = math.random(0, love.graphics.getHeight())
  end)
  every(1, function()
    if distance < 50 then points = points + 1 end
  end)
  after(game_time, function() stopped = true end)
end

function love.update(dt)
  if stopped then return end
  updateTimers(dt)

  time_left = math.max(0, time_left - dt)

  distance = math.floor(math.sqrt((player.x - enemy.x)^2 + (player.y - enemy.y)^2))
  local speed = 200
  if love.keyboard.isDown("a") then player.x = player.x - speed * dt end
  if love.keyboard.isDown("d") then player.x = player.x + speed * dt end
  if love.keyboard.isDown("w") then player.y = player.y - speed * dt end
  if love.keyboard.isDown("s") then player.y = player.y + speed * dt end
end

function love.draw()
  for _, s in ipairs(shots) do
    love.graphics.circle("fill", s.x, s.y, 10)
  end

  love.graphics.setColor(0.91, 0.29, 0.6)
  love.graphics.circle("fill", player.x, player.y, 24)
  love.graphics.setColor(1, 0, 0)
  love.graphics.circle("fill", enemy.x, enemy.y, 24)
  love.graphics.setColor(1, 1, 1)
  --love.graphics.line(player.x, player.y, enemy.x, enemy.y)

  love.graphics.setFont(font)
  love.graphics.print("POINTS: " .. points, 270, 85)
  love.graphics.print("TIME: " .. string.format("%.1f", time_left), 270, 140)
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end
end
