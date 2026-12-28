create index wksp_wsdosrm.drm_torden_tclasemov on
    wksp_wsdosrm.drm_torden (
        orden_tclasemov
    );


-- sqlcl_snapshot {"hash":"a87ac8087a53ff9054adc97536b4a89071124ea5","type":"INDEX","name":"DRM_TORDEN_TCLASEMOV","schemaName":"WKSP_WSDOSRM","sxml":"\n  <INDEX xmlns=\"http://xmlns.oracle.com/ku\" version=\"1.0\">\n   <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n   <NAME>DRM_TORDEN_TCLASEMOV</NAME>\n   <TABLE_INDEX>\n      <ON_TABLE>\n         <SCHEMA>WKSP_WSDOSRM</SCHEMA>\n         <NAME>DRM_TORDEN</NAME>\n      </ON_TABLE>\n      <COL_LIST>\n         <COL_LIST_ITEM>\n            <NAME>ORDEN_TCLASEMOV</NAME>\n         </COL_LIST_ITEM>\n      </COL_LIST>\n      \n   </TABLE_INDEX>\n</INDEX>"}