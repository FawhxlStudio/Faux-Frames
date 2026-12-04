// Script assets have changed for v2.3.0 see
// https://help.yoyogames.com/hc/en-us/articles/360005277377 for more information
function string_trim2(str, lead, xtra, trail) {
	
	// Args
	// (Trim Leading Whitespace?)
	// (Trim Extra/Redundant Whitespace?)
	// (Trim Trailing Whitespace?)
	
	// Init
	var ret_str = str
	var strl = string_length(ret_str)
	
	#region Logic
		
	    // Remove leading whitespace
	    while(string_char_at(ret_str,1) == " " and ret_str != " " and lead)
	        ret_str = string_copy(ret_str,2,strl)
		
	    // Remove redundant whitespace
	    while(string_count("  ",ret_str) > 0 and xtra)
	        ret_str = string_replace_all(ret_str,"  "," ")
        
	    // Remove trailing whitespace
	    while(string_char_at(ret_str,strl) == " " and trail)
	        ret_str = string_copy(ret_str,1,strl-1)
		
	#endregion
	
	return ret_str
	
}

function chance(percent) {
	
	// Args
	
	// Return result
	if(percent >= random_range(0,100)) return true
	else return false
	
}

function round2(num, dec) {
	
	// Args
	
	// Prepare Calc
	var base = 1
	repeat(dec) base = base*10
	
	// Return result
	return round(num*base)/base
	
}

function string_capital(str) {
	
	// Args
	
	// Set first char to uppercase and copy it into new string with first char taken out
	return string_upper(string_char_at(str,1)) + string_copy(str,2,string_length(str))
	
}

function string_capital_all(str) {
	
	// Args
	
	// Init
	var str_arr = FF_string_split(str," ")
	
	for(var i = 0; i < array_length_1d(str_arr); i++)
	    str_arr[i] = string_capital(str_arr[i])
	
	return string_join2(str_arr," ")
	
}

function FF_string_split(str, delim) {
	
	// Args
	
	// Init
	var ret_arr = []
	var arri = 0
	var strl = string_length(str)
	var ind = 1
	var str2 = ""
	
	// Iterate and Split
	// I don'true know why the +2 and +1 works but it just does, otherwise cuts off too early
	for(var i = 1; i <= strl+1; i++) {
		
	    if(delim != noone) {
			
	        if(string_char_at(str,i) == delim
	            or i == strl+1) {
				
	            if(str2 != "") {
					
	                ret_arr[arri] = str2
	                arri += 1
	                str2 = ""
					
	            }
				
	        } else str2 += string_char_at(str,i)
			
	    // If no delim, split all chars
	    } else {
			
	        ret_arr[i-1] = string_char_at(str,i)
	        if(i == strl) break
			
	    }
		
	}
	
	if(ret_arr == []) return noone
	else return ret_arr
	
}

function string_join2(str_arr, delim) {
	
	// Args
	
	// Init
	var ret_str = ""
	var arrl = array_length_1d(str_arr)
	
	for(var i = 0; i < arrl; i++) {
		
	    if(i == arrl-1) ret_str += str_arr[i]
	    else ret_str += str_arr[i] + delim
		
	}
	
	return ret_str
	
}

function string_num(_str) {
	
	// Args
	var str = _str
	
	// Init
	var str = string_trim2(str,true,true,false)
	var ret_str = ""
	
	// Remove all Not Nums
	var neg = (string_char_at(str,1) == "-")
	for(var i = 1; i < string_length(str)+1; i++)
	    ret_str += string_digits(string_char_at(str,i))
	
	if(neg and ret_str != "") ret_str = string(-int64(ret_str))
	
	return ret_str
	
}

function string_posnum(_str) {
	
	// Args
	var str = _str
	
	// Init
	var str = string_trim2(str,true,true,false)
	var ret_str = ""
	
	// If negative return nothing
	var neg = (string_char_at(str,1) == "-")
	if(neg) return ""
	
	// Remove all Not Nums
	for(var i = 1; i < string_length(str)+1; i++)
	    ret_str += string_digits(string_char_at(str,i))
	
	return ret_str
	
}

function string_negnum(_str) {
	
	// Args
	var str = _str
	
	// Init
	var str = string_trim2(str,true,true,false)
	var ret_str = ""
	
	// If NOT negative return nothing
	var neg = (string_char_at(str,1) == "-")
	if(!neg) return ""
	
	// Remove all Not Nums
	for(var i = 1; i < string_length(str)+1; i++)
	    ret_str += string_digits(string_char_at(str,i))
	
	return string(-int64(ret_str))
	
}

function string_alpha(_str) {
	
	// Args
	var str = _str
	
	// Init
	var str = string_trim2(str,true,true,false)
	var ret_str = ""
	
	// Remove all Not Nums
	for(var i = 1; i < string_length(str)+1; i++)
	    ret_str += string_letters(string_char_at(str,i))
	
	return ret_str
	
}

function string_alphanum(_str) {
	
	// Args
	var str = _str
	
	// Init
	var str = string_trim2(str,true,true,false)
	var ret_str = ""
	
	// Remove all Not Nums
	for(var i = 1; i < string_length(str)+1; i++)
	    ret_str += string_lettersdigits(string_char_at(str,i))
		
	return ret_str
	
}

function make_random_color_rgb(r_arr, g_arr, b_arr) {
	
	// Args
	
	return make_color_rgb(irandom_range(r_arr[0],r_arr[1]),irandom_range(g_arr[0],g_arr[1]),irandom_range(b_arr[0],b_arr[1]))
	
}

function get_color_rgb(col) {

// Args

var ret_arr = [0,0,0]
ret_arr[0] = color_get_red(col)
ret_arr[1] = color_get_green(col)
ret_arr[2] = color_get_blue(col)

return ret_arr
	
}

// A field path is [root_struct, key, ...]. Keys are strings (FFk or literals).
// Explicit paths keep literal text unambiguous even when it equals a key.
function FF_read_path(path) {
    
    if(!is_array(path) or array_length(path) < 2) return undefined
    
    var val = path[0]
    for(var i = 1; i < array_length(path); i++) {
        if(!is_struct(val) or !is_string(path[i])) return undefined
        val = val[$path[i]]
        if(is_undefined(val)) return undefined
    }
    
    return val
    
}

function string_complex_inline(str_arr) {
    
    var res_str = ""
    for(var i = 0; i < array_length(str_arr); i++) {
        var part = str_arr[i]
        if(is_array(part)) res_str += string(FF_read_path(part))
        else res_str += string(part)
    }
    
    return res_str
    
}

// Each row is literal text or an array of literal text and field paths.
function string_complex_multiline(str_arr) {
    
    var res_str = ""
    for(var iy = 0; iy < array_length(str_arr); iy++) {
        if(iy > 0) res_str += global.ff.FF.line_break
        
        var row = str_arr[iy]
        if(is_array(row)) res_str += string_complex_inline(row)
        else res_str += string(row)
    }
    
    return res_str
    
}

function pct(val, val_mn, val_mx) {
	
	// Params
	
	// Return PCT of value based on range as a val 0 to 1.
	return ( ( ( val - val_mn ) * 100 ) / ( val_mx - val_mn ) ) / 100
	
}

// Retain the original function name; the returned value is now a struct.
function map_val_arr(val_arr) {
    
    var res = {}
    for(var i = 0; i < array_length(val_arr); i++) {
        var path = val_arr[i]
        if(!is_array(path) or array_length(path) < 2) continue
        var key = path[array_length(path)-1]
        if(!is_string(key)) continue
        res[$key] = FF_read_path(path)
    }
    
    return res
    
}

function array_to_list(arr) {
	
	// Param
	
	// Init
	var res_list = FF_list_create()
	var arr_sz = array_length_1d(arr)
	
	// Add Array to List
	for(var i = 0; i < arr_sz; i++)
	    ds_list_add(res_list,arr[i])
	
	// If empty, destroy and set res to noone
	if(ds_list_empty(res_list)) {
		
	    FF_list_destroy(res_list)
	    res_list = noone
		
	}
	
	// Return
	return res_list
	
}

function list_to_array(l) {
	
	// NOTE: WILL NEED TO DESTROY LIST IF NEEDED AFTER SCRIPT
	// Param
	
	// Init
	var res_arr = []
	var l_sz = ds_list_size(l)
	
	// Add Array to List
	for(var i = 0; i < l_sz; i++)
	    res_arr[i] = l[|i]
	
	// If empty, destroy and set res to noone
	if(res_arr == [])
	    res_arr = noone
	
	// Return
	return res_arr
	
}

function list_pop(l) {
	
	// Params
	
	if(ds_exists(l,ds_type_list) and !ds_list_empty(l)) {
		
	    var rtn = l[|0]
	    ds_list_delete(l,0)
	    return rtn
		
	} else return noone
	
}

function FF_array_pop_front(arr) {
	
	/*
	 *  NOTE: Returns an arr,
	 *  i:0 = popped element,
	 *  i:1 = array supplied with popped element removed
	 */
	
	// Params
	
	if(!is_array(arr)) return noone
	var arr_len = array_length(arr)
	if(arr_len > 0) {
		
	    var rtn = arr[0]
	    var arr_rtn = []
	    if(arr_len == 1)
	        arr_rtn = noone
	    else array_copy(arr_rtn,0,arr,1,arr_len-1)
	    return [rtn,arr_rtn]
		
	} else return noone
	
}

function invert_array(arr) {
	
	var ret = []
	
	var arr_sz = array_length_1d(arr)
	for(var i = arr_sz-1; i >= 0; i--)
	    ret[abs(i-(arr_sz-1))] = arr[i]
	
	if(ret == []) return noone
	else return ret
	
}

function list_find_self(toFind, list) {
	
	// Params
	
	var l_sz = ds_list_size(list)
	for(var i = 0; i < l_sz; i++)
	    if(toFind == list[|i]) return i
	
	return noone
	
}

function string_word_count(str) {
	
	return array_length_1d(FF_string_split(str," "))
	
}

function list_to_string(l) {
	
	// Params
	
	var str_ret = ""
	for(var i = 0; i < ds_list_size(l); i++)
	    str_ret += l[|i]
	
	return str_ret
	
}

function string_extract_word(str, toGet, remove) {
	
	// Params
	
	// Init
	var word = ""
	var arr = FF_string_split(str," ")
	var ws = [string_extract_whitespace(str,toGet-1,false),string_extract_whitespace(str,toGet,false)]
	
	// Return noone if can'true extract
	if(array_length_1d(arr) < toGet) return noone
	else word = arr[toGet]
	
	// Return
	if(remove) return [word,ws,string_join2(array_del(arr,toGet)," ")]
	else return [word,ws,str]
	
}

function array_del(arr, ind) {
	
	//Params
	
	// Init
	var arrl = array_length_1d(arr)
	var ret_arr = []
	
	// Return orig arr if index out of bounds
	if(arrl < ind) return arr
	else {
		
	    // Build return arr, skipping element to remove
	    var ret_arr = []
	    for(var i = 0; i < arrl; i++)
	        if(i == ind) continue
	        else ret_arr[array_length_1d(ret_arr)] = arr[i]
		
	}
	
	return ret_arr
	
}

function string_wrap_count(str, w) {
	
	// Params
	
	// Init
	return floor(string_width(str)/w)
	
}

function list_split(l, li, remove) {
	
	// Params
	
	// Init
	var l_sz = ds_list_size(l)
	var l2 = FF_list_create()
	
	// Add from list to new list
	for(var i = li; i < l_sz; i++)
	    ds_list_add(l2,l[|i])
	
	// Remove from old list
	if(remove) while(li < ds_list_size(l))
	    ds_list_delete(l,li)
	
	// Return new List
	return l2
	
}

function list_join(src, dst, pos, destroy) {
	
	// Params
	
	// Init
	var src_sz = ds_list_size(src)
	var posi = 0
	
	// Add from src to dst
	for(var i = 0; i < src_sz; i++) {
		
	    if(pos != noone) {
			
	        ds_list_insert(dst,pos+posi,src[|i])
	        posi += 1
			
	    } else ds_list_add(dst,src[|i])
		
	}
	
	// Destroy src
	if(destroy) FF_list_destroy(src)
	
	// Return nothing
	return noone
	
}

function list_extract_string(l) {
	
	// Params
	
	// Init and Extract
	var str_ret = ""
	for(var i = 0; i < ds_list_size(l); i++)
	    str_ret += string(l[|i])
	
	// Return Extract
	return str_ret
	
}

function string_extract_whitespace(str, toGet, remove) {
	
	// Params
	
	// Init
	var len = string_length(str)
	var ret_arr = [""]
	var ret_arri = 0
	for(var i = 0; i < len+1; i++) {
		
	    var c = string_char_at(str,i)
		
	    if(ret_arr[ret_arri] != "" and c != " ") {
			
	        ret_arri += 1
	        ret_arr[ret_arri] = ""
			
	    } else if(c == " ") ret_arr[ret_arri] += c
		
	}
	
	if(ret_arr == [""]) return noone
	else return ret_arr[toGet]
	
}

function color_get_composite_percentage(color) {
	
	// Param
	
	// Init
	var rgb_arr = get_color_rgb(color)
	var sum = array_sum_of_elements_1d(rgb_arr)
	
	return round2(765/sum,2)
	
}

function array_sum_of_elements_1d(arr) {
	
	// Param
	
	// Init
	if(!array_is_numbers_1d(arr)) return noone
	var sum = 0
	var arr_len = array_length_1d(arr)
	
	// Add em' up!
	for(var i = 0; i < arr_len; i++)
	    sum += int64(arr[i])
	
	return sum
	
}

function array_is_numbers_1d(arr) {
	
	// Param
	
	// Init
	var arr_len = array_length_1d(arr)
	for(var i = 0; i < arr_len; i++)
	    if(!is_int64(arr[i])) return false
	
	return true
	
}

function array_dupe(_dst, src) {
	
	// Params
	
	// Init
	var dst = []
	
	// Return noone if src not array
	if(!is_array(src)) return noone
	
	array_copy(dst,0,src,0,array_length_1d(src))
	
	return dst
	
}
