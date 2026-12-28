create index wksp_wsdosrm.hao_torden_i3 on
    wksp_wsdosrm.hao_torden (
        orden_tclasemov
    );


-- sqlcl_snapshot {"hash":"9d3d67a52454e9e2035bc3ae5b2bfeeadbfe65d1","type":"INDEX","name":"HAO_TORDEN_I3","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>HAO_TORDEN_I3</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>HAO_TORDEN</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDEN_TCLASEMOV</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}