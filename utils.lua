function funspec.position(vector_or_x, y)
    if y then return {vector_or_x, y} end
    return {vector_or_x.x, vector_or_x.y}
end

function funspec.rect(x_or_v1, y_or_v2, w, h)
    if w then
        return {x_or_v1, y_or_v2, w, h}
    end
    return {x_or_v1.x, x_or_v1.y,y_or_v2.x, y_or_v2.y}
end
